<div align="center">

# capshell

**A modern bar for Hyprland + HyDE, built with [Quickshell](https://quickshell.org).**
Floating pills, a tabbed dashboard, popups for network, VPN, Bluetooth, sound and Discord,
following HyDE's theme colors, or any color you pick.

![capshell](docs/screenshots/hero.webp)

[Português (Brasil)](README.pt-BR.md)

</div>

---

## Contents

- [Features](#features)
- [Before you start (fresh Arch + HyDE)](#before-you-start-fresh-arch--hyde)
- [Install](#install)
- [Using it](#using-it)
- [Colors](#colors)
- [VPN (NetworkManager and OpenVPN files)](#vpn-networkmanager-and-openvpn-files)
- [Configuration](#configuration)
- [Commands](#commands)
- [Going back to Waybar / uninstall](#going-back-to-waybar--uninstall)
- [Troubleshooting](#troubleshooting)
- [How it works](#how-it-works)
- [Credits and license](#credits-and-license)

---

## Features

![bar](docs/screenshots/bar.webp)

From left to right:

| Pill | Shows | Click |
|---|---|---|
| Arch logo + workspaces | workspaces 1 to 5 always visible, plus any other occupied one | logo: HyDE menu · right click: app launcher · number: go to workspace · scroll: next/previous |
| Focused window | app in bold + title (`kitty ~/.config/hypr`) | |
| Date and time | day, date and clock | dashboard, **Overview** tab |
| Music | what is playing (YouTube Music in the browser, Spotify, mpv...) with a progress line | **Media** tab · pause button · scroll: next/previous track |
| `‹` | system tray (nm-applet, Discord, udiskie...), collapsed | expands the icons |
| Discord / Telegram | a dot when a new message arrives | messages popup · right click: open the app |
| Weather and CPU | outside temperature and CPU usage | **Weather** and **Performance** tabs |
| Network, VPN, Bluetooth, sound | state of each | one popup each · sound: scroll changes volume, middle click mutes |
| Gear, menu, power | | **Settings** tab · HyDE menu · HyDE's power menu (unchanged) |

### Dashboard (5 tabs)

| Overview | Media |
|---|---|
| ![](docs/screenshots/dash-overview.webp) | ![](docs/screenshots/dash-media.webp) |
| **Performance** | **Weather** |
| ![](docs/screenshots/dash-performance.webp) | ![](docs/screenshots/dash-weather.webp) |
| **Settings** | |
| ![](docs/screenshots/dash-settings.webp) | |

- **Overview:** weather, user and uptime, big clock, calendar, CPU/memory/disk and the current song with a spinning cover. Hover the avatar and click the pencil to pick your picture.
- **Media:** album cover (sharp HD covers for YouTube / YouTube Music, even though the browser only hands out a 60 px thumbnail), audio visualizer (cava), progress, controls, player volume and the other open audio sources.
- **Performance:** CPU and GPU temperature (NVIDIA or AMD), memory, network and disk.
- **Weather:** now, the next hours and the next 5 days ([Open-Meteo](https://open-meteo.com): free, no account).
- **Settings:** Wi-Fi, Bluetooth, Focus (do not disturb), Night light, Airplane mode and Caffeine (keeps the screen on), volume, brightness and microphone, and the bar colors.

### Popups

| Network | VPN | Bluetooth | Sound |
|---|---|---|---|
| ![](docs/screenshots/pop-network.webp) | ![](docs/screenshots/pop-vpn.webp) | ![](docs/screenshots/pop-bluetooth.webp) | ![](docs/screenshots/pop-sound.webp) |

| Discord | HyDE menu |
|---|---|
| ![](docs/screenshots/pop-messages.webp) | ![](docs/screenshots/pop-hyde.webp) |

- **Network:** Wi-Fi networks with the password typed right there; without Wi-Fi hardware it shows the cable (IP, speed, traffic).
- **VPN:** NetworkManager profiles (WireGuard, OpenVPN...) and your own `.ovpn` files, one click to connect or disconnect. See [VPN](#vpn-networkmanager-and-openvpn-files).
- **Discord:** the latest messages that arrived as notifications and, during a voice call, mute and deafen buttons. Those buttons only act on this PC: Discord does not know about them.
- **HyDE menu:** the same options as the Waybar menu (animations, wallpaper, theme, wallbash mode, workflows, lockscreen, hyprsunset, shaders, keybinds), plus the bar colors. It opens from the `≡` button and from the Arch logo.

---

## Before you start (fresh Arch + HyDE)

If you **already use HyDE**, skip to [Install](#install).

If you just installed Arch:

1. **Install Arch** with `archinstall` (the *minimal* profile is fine). Pick **NetworkManager** for networking and create a user with **sudo**.
2. **Log in as your user** (not root) and install git:
   ```bash
   sudo pacman -S --needed git base-devel
   ```
3. **Install HyDE** (it brings Hyprland, Waybar, themes and the rest):
   ```bash
   git clone --depth 1 https://github.com/HyDE-Project/HyDE ~/HyDE
   cd ~/HyDE/Scripts
   ./install.sh
   ```
   Answer the questions and reboot at the end.
4. Log in. You should see Hyprland with HyDE's Waybar at the top. You are ready for capshell.

> **Tip:** in HyDE the terminal opens with `SUPER + T` and `SUPER + /` lists every shortcut.

---

## Install

Open a terminal and run:

```bash
git clone https://github.com/CapGuizera/capshell ~/capshell
cd ~/capshell
./install.sh
```

The installer:

1. installs what is missing with `pacman`, asking for your password only then: `quickshell`, `python`, `networkmanager`, `cava`, the `inter-font` and `ttf-jetbrains-mono` fonts, `qt6-svg` and `qt6-5compat`;
2. copies the bar to `~/.config/quickshell/capshell/` and the `capshell` command to `~/.local/bin/`;
3. creates `~/.config/capshell/config.json` with the default options;
4. puts the `capshell.dcol` color template in HyDE's wallbash folder, so the bar follows the theme;
5. adds **one line** at the end of `~/.config/hypr/hyprland.lua`, after backing it up to `.bak-capshell-*`:
   ```lua
   pcall(require, "capshell")
   ```
6. asks whether to switch from Waybar to capshell right away.

Answered "yes"? The new bar is already there. Otherwise run `capshell use-capshell` whenever you want, or log out and back in.

Optional, for Bluetooth, the settings apps behind right clicks and the avatar picker:

```bash
sudo pacman -S bluez bluez-utils blueman pavucontrol zenity imagemagick
sudo systemctl enable --now bluetooth
```

> Nothing from HyDE is deleted. Waybar stays installed and comes back with `capshell use-waybar`.

---

## Using it

- **Left click** opens the matching popup or tab; clicking again, clicking outside or pressing `Esc` closes it.
- **Right click** is the handy shortcut: the logo opens the app launcher, Discord opens Discord, network/Bluetooth/sound open their full settings app, CPU opens the system monitor, power opens HyDE's other power menu style.
- **Scroll:** on the workspaces it switches workspace, on sound it changes the volume, on music it skips tracks.
- **Music:** any MPRIS player shows up: YouTube Music or YouTube in Firefox/Chrome, Spotify, mpv, VLC... With several open, choose which one to control in **Media > Sources**.
- **Discord/Telegram:** the bar keeps the latest messages that arrived as notifications. If Discord notifications are off, the list stays empty.
- **Avatar:** hover it in **Overview** and click the pencil. The picture is cropped to a square and saved as `~/.config/capshell/avatar.png` (your `~/.face` and login screen are left alone).

---

## Colors

Out of the box the bar uses HyDE's **wallbash** colors, so the usual shortcuts keep working and the bar changes with them, without restarting:

| Shortcut | Does |
|---|---|
| `SUPER + SHIFT + T` | pick a theme |
| `SUPER + SHIFT + W` | pick a wallpaper |
| `SUPER + ALT + →` / `←` | next / previous wallpaper |
| `SUPER + SHIFT + R` | wallbash mode (colors from the wallpaper or the theme, light/dark) |

| Agency | Catppuccin Macchiato |
|---|---|
| ![](docs/screenshots/theme-Agency.webp) | ![](docs/screenshots/theme-Catppuccin-Macchiato.webp) |
| **Obsidian Purple** | **DEVGRU** |
| ![](docs/screenshots/theme-Obsidian-Purple.webp) | ![](docs/screenshots/theme-DEVGRU.webp) |

**Picking colors yourself:** open **HyDE menu > Bar colors** (or the **Settings** tab):

- **Accent:** the first swatch follows the wallpaper; the others are fixed colors; or type any hex (`ff79c6`) and press **Apply**.
- **Background:** *Wallpaper* (from wallbash), *Tinted* (dark, tinted with your accent) or *Black*.
- **Custom color:** click the dot next to the hex field for a visual picker (saturation/brightness square and hue bar), or the eyedropper to take any color from the screen (needs `hyprpicker`).
- **Terminal:** *Automatic* follows the bar background: with *Wallpaper* the terminal keeps HyDE's colors and stays translucent, with *Tinted* or *Black* it gets the bar's color and turns opaque. *Dark* is always a dark, opaque terminal, whatever the bar uses. It writes `~/.config/kitty/capshell.conf` and the opacity rule lives in `hypr/capshell.lua`.
- **Whole system** (on by default): the terminal, GTK and Qt apps, rofi and window borders use the same colors, even on a wallpaper with other colors. capshell rewrites HyDE's palette for the current wallpaper with your hue and asks HyDE to repaint (`scripts/syscolors.py`); it does it again after every wallpaper change. Turn it off, or pick the wallpaper dot and the *Wallpaper* background, to get HyDE's own colors back (the original palette is kept in `~/.cache/capshell/syscolors/`).

| Pink accent, tinted background | Green accent, black background |
|---|---|
| ![](docs/screenshots/custom-pink.webp) | ![](docs/screenshots/custom-green.webp) |

The choice is saved in `~/.config/capshell/colors.json`. Pick the wallpaper swatch and the *Wallpaper* background to follow the theme again.

HyDE's **Waybar layout** shortcuts (`SUPER + ALT + ↑/↓`) do nothing while capshell is on, because Waybar is off.

---

## VPN (NetworkManager and OpenVPN files)

The VPN popup lists:

1. **NetworkManager profiles** (WireGuard, OpenVPN...): one click connects or disconnects, no password needed.
2. **OpenVPN files** (`.ovpn`), for example Hack The Box / TryHackMe lab packs. They are read from:
   - a list file, one `name|/path/file.ovpn` per line, `~/.capvpn_list` by default (the same format used by the CapVPN script), and/or
   - `"vpn": { "openvpn": [...] }` in `config.json`.

   Clicking a profile asks for your password right in the popup (it goes straight to `sudo`, like the CapVPN script, and is never stored; if sudo is already unlocked it connects without asking), stops the other OpenVPN profile if one is running and starts the new one in the background. The popup shows *Connecting…* until the tunnel gets its IP, then the IP and a timer. The log goes to `$XDG_RUNTIME_DIR/capshell-openvpn.log`. Only OpenVPN processes of your listed profiles are ever stopped, never NetworkManager's.
3. **Other tunnels** (ZeroTier, Tailscale, a WireGuard you started by hand) are shown **read-only**: the bar never touches them.

Example `~/.capvpn_list`:

```
HTB Academy|/home/you/vpn/academy.ovpn
HTB Labs|/home/you/vpn/lab_you.ovpn
```

Needs `openvpn` (`sudo pacman -S openvpn`). Prefer the system password dialog? Set `"vpn": { "auth": "polkit" }` (uses `pkexec` and a polkit agent such as HyDE's `hyprpolkitagent`).

---

## Configuration

Everything is optional. Edit with `capshell config` (or open `~/.config/capshell/config.json`). The bar reloads it on save.

```jsonc
{
    "language": "auto",          // "auto" (follows $LANG), "en" or "pt"
    "workspaces": 5,             // how many workspaces are always visible
    "clock24h": true,
    "showSeconds": false,
    "avatar": "",                // picture path; empty = ~/.config/capshell/avatar.png, then ~/.face
    "tray": true,                // system tray behind the chevron
    "excludeScreens": [],        // outputs that never get a bar, e.g. ["HEADLESS-2"]
    "weather": {
        "city": "",              // e.g. "Lisbon". Empty = approximate city from your IP
        "latitude": null,        // or exact coordinates
        "longitude": null,
        "units": "metric"        // "metric" (°C, km/h) or "imperial" (°F, mph)
    },
    "messengers": {
        "capture": true,         // false = do not keep Discord/Telegram messages
        "discord": "discord",    // command that opens Discord (e.g. "vesktop")
        "telegram": "Telegram"
    },
    "vpn": {
        "openvpnList": "~/.capvpn_list",
        "openvpn": [],           // e.g. [{ "name": "Lab", "config": "~/vpn/lab.ovpn" }]
        "auth": "sudo"           // "sudo" (password typed in the popup) or "polkit" (system dialog)
    },
    "media": {
        "hdCovers": true,        // HD covers for YouTube / YouTube Music (from i.ytimg.com)
        "ignore": ["web.whatsapp.com", "web.telegram.org", "discord.com"]
                                 // sites whose audio (voice messages) never replaces the song in the bar
    },
    "commands": {                // what each button runs
        "launcher": "hyde-shell rofilaunch",
        "power": "hyde-shell logoutlaunch 2",
        "powerAlt": "hyde-shell logoutlaunch 1",
        "networkSettings": "nm-connection-editor",
        "bluetoothSettings": "blueman-manager",
        "soundSettings": "pavucontrol",
        "systemMonitor": "hyde-shell system.monitor"
    }
}
```

The real file is plain JSON: the comments above are just explanations, do not copy them.

---

## Commands

| Command | Does |
|---|---|
| `capshell use-capshell` | turn capshell on (and keep it on next logins) |
| `capshell use-waybar` | go back to HyDE's Waybar (and keep it on next logins) |
| `capshell restart` | restart the bar |
| `capshell status` | show what is running |
| `capshell config` | open the config file |
| `capshell logs` | show the log, for when something goes wrong |
| `capshell ipc dashboard media` | open a dashboard tab (`overview`, `media`, `performance`, `weather`, `settings`) |
| `capshell ipc toggle network` | open/close a popup (`network`, `vpn`, `bluetooth`, `sound`, `messages`, `hyde`) |

Want a keyboard shortcut for the dashboard? Add to `~/.config/hypr/hyprland.lua`:

```lua
hl.bind("SUPER + D", hl.dsp.exec_cmd("capshell ipc dashboard overview"), {
    description = "[capshell] dashboard",
})
```

Check with `SUPER + /` first that the combination is not taken.

---

## Going back to Waybar / uninstall

- **Just switch back:** `capshell use-waybar`. To return to capshell: `capshell use-capshell`.
- **Remove everything:**
  ```bash
  cd ~/capshell
  ./uninstall.sh            # keeps ~/.config/capshell (config, colors, avatar)
  ./uninstall.sh --purge    # also deletes config and cache
  ```
  The uninstaller brings Waybar back, removes the line from `hyprland.lua` and deletes the files the installer created.

---

## Troubleshooting

**I logged in and there is no bar at all.**
Run `capshell logs`. If it says `qs: command not found`, install Quickshell: `sudo pacman -S quickshell`. To get a bar meanwhile: `capshell use-waybar`.

**Two bars showed up.**
Run `capshell restart`. capshell stops Waybar and blocks its service until the next boot, because HyDE tries to restart it on every theme change.

**YouTube Music shows up, but without time or a progress bar.**
Firefox does not report track length to the system. The bar shows `--:--` and an animated line instead. In Chrome/Chromium, Spotify and mpv the progress works normally.

**Tray icons (Discord, nm-applet) disappeared after switching bars.**
Some apps only register their icon when they start. Close and reopen the app.

**The weather shows the wrong city.**
By default the city comes from your IP. Set `"city"` (or latitude/longitude) in `config.json`.

**Clicking an OpenVPN profile does nothing.**
Check that `openvpn` is installed and that your user can use `sudo`. With `"auth": "polkit"` a polkit agent must be running (HyDE starts `hyprpolkitagent`). Then and look at `$XDG_RUNTIME_DIR/capshell-openvpn.log`.

**My Hyprland config is the old one (`hyprland.conf`, no `hyprland.lua`).**
The installer notices and adds a block to `~/.config/hypr/userprefs.conf` instead of the Lua line.

**What does the bar keep about my messages?**
Only what already showed up as a notification on your screen (sender, snippet and time), in `~/.cache/capshell/messages.json`, on your PC: the latest 40. Nothing is sent anywhere. To keep nothing, set `"capture": false`.

**What data leaves my PC?**
The weather lookup (your coordinates go to Open-Meteo and, if you did not set a city, your IP goes to ipinfo.io once a day to find it) and, while YouTube plays, the HD cover from `i.ytimg.com` (turn off with `"hdCovers": false`).

---

## How it works

```
~/.config/quickshell/capshell/
├── shell.qml              bar + popup layer on each monitor, IPC commands
├── bar/                   the bar's pills
├── dashboard/             the dashboard and its 5 tabs
├── popups/                network, VPN, Bluetooth, sound, Discord and HyDE menu
├── components/            visual pieces (icons, sliders, cards, color picker...)
├── services/              data: theme, media (MPRIS), audio (PipeWire), Bluetooth (BlueZ),
│                          network (NetworkManager + OpenVPN), weather, stats, messages
└── scripts/               stats.py, net.py, weather.py, notifwatch.py, pick-avatar.sh
```

- **Colors:** `~/.config/hyde/wallbash/always/capshell.dcol` is a wallbash template. On every theme or wallpaper change HyDE renders `~/.cache/hyde/wallbash/capshell.json`, and the bar watches that file. Your own picks live in `~/.config/capshell/colors.json`.
- **Login:** `~/.config/hypr/capshell.lua` replaces the command HyDE uses to start the bar (`hyde.config.start.bar`) with `capshell autostart`, and adds blur rules for the `capshell-bar` and `capshell-popup` layers.
- **Workspaces:** commands use the new Hyprland Lua syntax (`hl.dsp.focus`) and fall back to the old syntax when needed.
- **Messages:** `notifwatch.py` only **watches** notifications with `dbus-monitor`. Your notification daemon (swaync or dunst) keeps working as before.
- **Performance:** the GPU is only queried while the dashboard is open, so it does not wake up the dedicated GPU on laptops, and the audio visualizer only runs on the Media tab.

To make screenshots, run the bar with sample data: `CAPSHELL_DEMO=1 qs -p ~/capshell/quickshell`.

---

## Credits and license

- Code under the [MIT](LICENSE) license.
- Interface icons: [Lucide](https://lucide.dev) (ISC). Logos (Arch, Discord, Telegram, YouTube Music, Spotify): [Simple Icons](https://simpleicons.org) (CC0). Trademarks belong to their owners.
- Built on [Quickshell](https://quickshell.org) and [HyDE](https://github.com/HyDE-Project/HyDE).
