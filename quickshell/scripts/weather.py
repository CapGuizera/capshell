#!/usr/bin/env python3
"""capshell - clima via Open-Meteo (gratis, sem chave).

Localizacao, nesta ordem:
  1. latitude/longitude em ~/.config/capshell/config.json  ("weather": {...})
  2. "city" no mesmo arquivo (geocoding do Open-Meteo)
  3. localizacao aproximada pelo IP (ipinfo.io), guardada por 24 h

Imprime um JSON normalizado e grava copia em ~/.cache/capshell/weather.json.
"""
import json
import os
import sys
import time
import urllib.parse
import urllib.request

HOME = os.path.expanduser("~")
CONF = os.path.join(os.environ.get("XDG_CONFIG_HOME", HOME + "/.config"), "capshell", "config.json")
CACHE_DIR = os.path.join(os.environ.get("XDG_CACHE_HOME", HOME + "/.cache"), "capshell")
LOC_CACHE = os.path.join(CACHE_DIR, "location.json")
OUT_CACHE = os.path.join(CACHE_DIR, "weather.json")
UA = {"User-Agent": "capshell-weather/1.0"}


def get(url, timeout=12):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read().decode())


def load_conf():
    try:
        with open(CONF) as f:
            return json.load(f).get("weather", {}) or {}
    except (OSError, ValueError):
        return {}


def location(conf):
    lat, lon = conf.get("latitude"), conf.get("longitude")
    if lat is not None and lon is not None:
        return float(lat), float(lon), conf.get("city") or ""
    city = (conf.get("city") or "").strip()
    key = "city:" + city if city else "ip"
    try:
        with open(LOC_CACHE) as f:
            c = json.load(f)
        if c.get("key") == key and time.time() - c.get("ts", 0) < 86400:
            return c["lat"], c["lon"], c.get("name", "")
    except (OSError, ValueError, KeyError):
        pass
    if city:
        q = urllib.parse.urlencode({"name": city.split(",")[0], "count": 1, "format": "json"})
        res = get("https://geocoding-api.open-meteo.com/v1/search?" + q).get("results") or []
        if not res:
            raise RuntimeError(f"cidade nao encontrada: {city}")
        lat, lon, name = res[0]["latitude"], res[0]["longitude"], res[0]["name"]
    else:
        ip = get("https://ipinfo.io/json")
        lat, lon = map(float, ip["loc"].split(","))
        name = ip.get("city", "")
    os.makedirs(CACHE_DIR, exist_ok=True)
    with open(LOC_CACHE, "w") as f:
        json.dump({"key": key, "lat": lat, "lon": lon, "name": name, "ts": time.time()}, f)
    return lat, lon, name


def main():
    conf = load_conf()
    imperial = conf.get("units", "metric") == "imperial"
    lat, lon, name = location(conf)
    q = {
        "latitude": lat,
        "longitude": lon,
        "current": "temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,"
                   "wind_speed_10m,is_day,visibility",
        "hourly": "temperature_2m,weather_code,is_day",
        "daily": "weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset",
        "timezone": "auto",
        "forecast_days": 6,
        "forecast_hours": 8,
    }
    if imperial:
        q.update(temperature_unit="fahrenheit", wind_speed_unit="mph")
    d = get("https://api.open-meteo.com/v1/forecast?" + urllib.parse.urlencode(q))
    cur, hr, dy = d["current"], d["hourly"], d["daily"]

    hourly = []
    now_hour = cur["time"][:13]
    for i, t in enumerate(hr["time"]):
        if t[:13] <= now_hour:
            continue
        hourly.append({"time": t[11:16], "temp": round(hr["temperature_2m"][i]),
                       "code": hr["weather_code"][i], "is_day": hr["is_day"][i]})
    daily = [{"date": dy["time"][i], "max": round(dy["temperature_2m_max"][i]),
              "min": round(dy["temperature_2m_min"][i]), "code": dy["weather_code"][i]}
             for i in range(len(dy["time"]))]
    vis = cur.get("visibility")
    out = {
        "ok": True,
        "city": name,
        "units": "imperial" if imperial else "metric",
        "current": {
            "temp": round(cur["temperature_2m"]),
            "feels": round(cur["apparent_temperature"]),
            "humidity": cur["relative_humidity_2m"],
            "wind": round(cur["wind_speed_10m"]),
            "visibility": round(vis / (1609.34 if imperial else 1000)) if vis is not None else None,
            "code": cur["weather_code"],
            "is_day": cur["is_day"],
        },
        "today": {"max": daily[0]["max"], "min": daily[0]["min"],
                  "sunrise": dy["sunrise"][0][11:16], "sunset": dy["sunset"][0][11:16]},
        "hourly": hourly[:6],
        "daily": daily[:5],
        "updated": int(time.time()),
    }
    os.makedirs(CACHE_DIR, exist_ok=True)
    tmp = OUT_CACHE + ".tmp"
    with open(tmp, "w") as f:
        json.dump(out, f)
    os.replace(tmp, OUT_CACHE)
    print(json.dumps(out))


if __name__ == "__main__":
    try:
        main()
    except Exception as e:  # sem rede, API fora etc.: a barra mostra o ultimo cache
        print(json.dumps({"ok": False, "error": str(e)}))
