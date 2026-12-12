#!/usr/bin/env python3
"""capshell - estatisticas do sistema.

Imprime uma linha JSON por intervalo. Le comandos pela entrada padrao:
  "detail 1"  -> passa a ler GPU e a atualizar mais rapido (painel aberto)
  "detail 0"  -> volta ao modo economico (so o que a barra mostra)

A GPU so e consultada no modo detalhado: em notebook com placa hibrida,
perguntar a temperatura a cada 2 s acorda a dGPU e gasta bateria.
"""
import ctypes
import glob
import json
import os
import select
import shutil
import sys
import time

detail = False


def read(path, default=""):
    try:
        with open(path) as f:
            return f.read()
    except OSError:
        return default


# ---------------------------------------------------------------- CPU
_last_cpu = None


def cpu_percent():
    global _last_cpu
    parts = read("/proc/stat").split("\n", 1)[0].split()[1:]
    if not parts:
        return 0.0
    vals = list(map(int, parts))
    idle = vals[3] + (vals[4] if len(vals) > 4 else 0)
    total = sum(vals[:8])
    if _last_cpu is None:
        _last_cpu = (idle, total)
        return 0.0
    di, dt = idle - _last_cpu[0], total - _last_cpu[1]
    _last_cpu = (idle, total)
    return round(100.0 * (1 - di / dt), 1) if dt > 0 else 0.0


def find_hwmon(names):
    for h in sorted(glob.glob("/sys/class/hwmon/hwmon*")):
        if read(h + "/name").strip() in names:
            return h
    return None


CPU_HWMON = find_hwmon({"coretemp", "k10temp", "zenpower", "cpu_thermal", "soc_thermal"}) \
    or find_hwmon({"acpitz"})


def cpu_temp():
    if not CPU_HWMON:
        return None
    # coretemp: temp1 = Package id 0 ; k10temp: temp1 = Tctl
    v = read(CPU_HWMON + "/temp1_input").strip()
    return round(int(v) / 1000) if v.isdigit() else None


# ---------------------------------------------------------------- memoria
def memory():
    info = {}
    for line in read("/proc/meminfo").splitlines():
        k, _, v = line.partition(":")
        info[k] = int(v.split()[0]) * 1024 if v.strip() else 0
    total = info.get("MemTotal", 0)
    avail = info.get("MemAvailable", 0)
    return total - avail, total


# ---------------------------------------------------------------- rede
_last_net = None


def default_iface():
    for line in read("/proc/net/route").splitlines()[1:]:
        f = line.split()
        if len(f) > 2 and f[1] == "00000000":
            return f[0]
    return None


def net_rates():
    global _last_net
    iface = default_iface()
    rx = tx = 0
    for line in read("/proc/net/dev").splitlines()[2:]:
        name, _, rest = line.partition(":")
        if name.strip() == iface:
            f = rest.split()
            rx, tx = int(f[0]), int(f[8])
    now = time.monotonic()
    rates = (0, 0)
    if _last_net and _last_net[0] == iface:
        dt = now - _last_net[1]
        if dt > 0:
            rates = (max(0, (rx - _last_net[2]) / dt), max(0, (tx - _last_net[3]) / dt))
    _last_net = (iface, now, rx, tx)
    return iface, rates


# ---------------------------------------------------------------- GPU
class Nvml:
    def __init__(self):
        self.ok = False
        try:
            self.lib = ctypes.CDLL("libnvidia-ml.so.1")
            if self.lib.nvmlInit_v2() != 0:
                return
            self.dev = ctypes.c_void_p()
            if self.lib.nvmlDeviceGetHandleByIndex_v2(0, ctypes.byref(self.dev)) != 0:
                return
            name = ctypes.create_string_buffer(96)
            self.lib.nvmlDeviceGetName(self.dev, name, 96)
            self.name = name.value.decode(errors="ignore")
            self.ok = True
        except OSError:
            pass

    def sample(self):
        t = ctypes.c_uint()
        temp = t.value if self.lib.nvmlDeviceGetTemperature(self.dev, 0, ctypes.byref(t)) == 0 else None

        class Util(ctypes.Structure):
            _fields_ = [("gpu", ctypes.c_uint), ("memory", ctypes.c_uint)]
        u = Util()
        util = u.gpu if self.lib.nvmlDeviceGetUtilizationRates(self.dev, ctypes.byref(u)) == 0 else None
        return temp, util


def amd_gpu():
    for card in sorted(glob.glob("/sys/class/drm/card*/device")):
        busy = read(card + "/gpu_busy_percent").strip()
        if not busy:
            continue
        temp = None
        for h in glob.glob(card + "/hwmon/hwmon*/temp1_input"):
            v = read(h).strip()
            if v.isdigit():
                temp = round(int(v) / 1000)
        return temp, int(busy)
    return None


_nvml = None


def gpu():
    global _nvml
    if _nvml is None:
        _nvml = Nvml()
    if _nvml.ok:
        t, u = _nvml.sample()
        return {"gpu_temp": t, "gpu_util": u, "gpu_name": _nvml.name}
    amd = amd_gpu()
    if amd:
        return {"gpu_temp": amd[0], "gpu_util": amd[1], "gpu_name": "AMD GPU"}
    return {}


# ---------------------------------------------------------------- laco
_disk = (0, 0, 0.0)


def disk():
    global _disk
    if time.monotonic() - _disk[2] > 30:
        try:
            u = shutil.disk_usage("/")
            _disk = (u.used, u.total, time.monotonic())
        except OSError:
            pass
    return _disk[0], _disk[1]


def main():
    global detail
    cpu_percent()
    net_rates()
    while True:
        used, total = memory()
        iface, (rx, tx) = net_rates()
        d_used, d_total = disk()
        out = {
            "cpu": cpu_percent(),
            "cpu_temp": cpu_temp(),
            "mem_used": used,
            "mem_total": total,
            "iface": iface,
            "net_rx": round(rx),
            "net_tx": round(tx),
            "disk_used": d_used,
            "disk_total": d_total,
            "uptime": int(float(read("/proc/uptime", "0").split()[0])),
        }
        if detail:
            out.update(gpu())
        print(json.dumps(out), flush=True)

        timeout = 1.5 if detail else 2.5
        end = time.monotonic() + timeout
        while True:
            left = end - time.monotonic()
            if left <= 0:
                break
            r, _, _ = select.select([sys.stdin], [], [], left)
            if not r:
                break
            line = sys.stdin.readline()
            if not line:  # quickshell fechou a entrada: continua sem comandos
                time.sleep(max(0, end - time.monotonic()))
                break
            if line.startswith("detail"):
                detail = line.strip().endswith("1")
                break


if __name__ == "__main__":
    try:
        main()
    except (KeyboardInterrupt, BrokenPipeError):
        pass
