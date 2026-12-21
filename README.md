<h1 align="center">Calamity Shell</h1>

<p align="center">
  A feature-rich, morphing Quickshell desktop shell for Hyprland on Linux.<br>
  Built on <a href="https://github.com/caelestia-dots/shell">Caelestia</a> with a Calamity identity,
  shell scaling, movable panels, GitHub contributions, an AUR/pacman GUI and blur tuning.
</p>

<p align="center">
  <a href="https://github.com/zer0static/calamity/commits/main"><img src="https://img.shields.io/github/last-commit/zer0static/calamity?style=flat-square&labelColor=101418&color=9ccbfb" alt="Last commit"></a>
  <a href="https://github.com/zer0static/calamity/stargazers"><img src="https://img.shields.io/github/stars/zer0static/calamity?style=flat-square&labelColor=101418&color=b9c8da" alt="Stars"></a>
  <a href="https://github.com/zer0static/calamity/blob/main/LICENSE"><img src="https://img.shields.io/github/license/zer0static/calamity?style=flat-square&labelColor=101418&color=d3bfe6" alt="License"></a>
</p>

---

## Showcase

<table>
  <tr>
    <td width="25%"><a href="docs/screenshots/desktop-widgets.webp"><img src="docs/screenshots/desktop-widgets.webp" alt="Desktop widgets"></a></td>
    <td width="25%"><a href="docs/screenshots/media-equalizer.webp"><img src="docs/screenshots/media-equalizer.webp" alt="Media and equalizer"></a></td>
    <td width="25%"><a href="docs/screenshots/overview.webp"><img src="docs/screenshots/overview.webp" alt="Window overview"></a></td>
    <td width="25%"><a href="docs/screenshots/launcher-ai.webp"><img src="docs/screenshots/launcher-ai.webp" alt="Launcher AI"></a></td>
  </tr>
  <tr>
    <td width="25%"><a href="docs/screenshots/sidebar-todo.webp"><img src="docs/screenshots/sidebar-todo.webp" alt="Sidebar to-do and utilities"></a></td>
    <td width="25%"><a href="docs/screenshots/settings-audio.webp"><img src="docs/screenshots/settings-audio.webp" alt="Settings and audio"></a></td>
    <td width="25%"><a href="docs/screenshots/updates-phone.webp"><img src="docs/screenshots/updates-phone.webp" alt="Updates and phone"></a></td>
    <td width="25%"><a href="docs/screenshots/dev-workspace.webp"><img src="docs/screenshots/dev-workspace.webp" alt="Development workspace"></a></td>
  </tr>
</table>

---

## Features

### Calamity additions

- **Whole-shell scaling** — scale every panel, icon, font, padding and radius together with `appearance.scale`. Adjust it in *Nexus → Wallpaper & style → Shell size*, with `scaleUp` / `scaleDown` / `scaleReset` shortcuts and the `appearance` IPC target.
- **Free panel placement** — every panel (bar, dashboard, launcher, notifications, OSD, session, sidebar, utilities) supports an anchor and X/Y offsets through its `placement` config and the *Position* controls in each panel's Nexus page. The `panel` IPC target supports `setAnchor`, `move`, `setOffset` and `reset`.
- **Layout editor** — drag bar, launcher, dashboard, notch, popups and widgets into place from *Nexus → Layout*.
- **GitHub dashboard tab** — profile summary and contribution heatmap on the dashboard. Set `general.github.username` and an optional token in *Nexus → Services → GitHub*.
- **AUR/pacman package manager GUI** — search, inspect, install, remove and update official and AUR packages with an integrated console. Open it with the `packages` shortcut, the launcher's *Packages* action, or `packageManager` IPC. Select `yay` or `paru` as the AUR helper in *Nexus → Services → Packages*.
- **Native blur tuning** — tune Hyprland's native `decoration:blur:size` (strength) and `decoration:blur:passes` from *Nexus → Wallpaper & style → Blur tuning*, or through the `blur` IPC target.
- **Calamity identity** — renamed binaries, QML modules (`Calamity.*`), config paths and state directories, with an installer that replaces upstream Caelestia and other forks.

### Desktop, widgets & wallpapers

- **Desk editor** — zoomed-out desktop editing: drag widgets in, resize from any corner, and open each panel's settings from its page.
- **Desktop widgets** — 30+ draggable cards in multiple surface styles, including clocks, calendar, weather, media, resources, notes, to-do, countdowns and system metrics.
- **Desktop lyrics & visualiser** — synced word-by-word lyrics and a spectrum visualiser with styles, colours and response curves.
- **Dynamic island notch** — clock, media, timers, notifications, dropped files, mic/camera indicators and password prompts in a morphing top pill.
- **Drop shelf** — drag files in from any window and drop them out anywhere.
- **Wallpapers** — live/video wallpapers, per-screen wallpapers, slideshow rotation, random/filter controls, custom login frame, and optional Wallpaper Engine (`skwd-paper-v2`) support.
- **Splash text, snow, festive lights, photos and mini-games** including the dino game in an empty notification dock.

### Panels, layout & navigation

- **Movable, configurable panels** — bar (left/right/top/bottom with hide-on-desktop middle), launcher, dashboard, OSD, session menu, sidebar, notifications, utilities and popups with per-panel edge/side/position settings.
- **Window overview** — all workspaces and windows in one grid, with drag-to-rearrange, Super+drag, 4-finger swipe and left-edge reveal.
- **Workspace window previews** — live hover previews of windows in the taskbar.
- **Customisable control centre** — choose, order and resize utilities cards; drag hidden quick toggles out of the tray.
- **Dashboard grid** — editable home page grid of resizable cards, quick toggles, sliders and widgets.
- **Hot corners** — assign overview, sidebar, screenshot, OCR, Google Lens, colour picker or QR scanner to each screen corner.
- **Session menu** — choose and reorder lock, logout, shutdown, sleep and reboot actions, plus a fullscreen power hub.
- **Window switcher & rescue** — Alt+Tab through windows with live previews; bring back windows trapped off-screen.
- **Floating mode** — toggle per workspace or globally.

### Lock screen, login & security

- **Lock screen editor** — drag, resize and restyle lock screen elements, with ready-made presets.
- **SDDM login theme** — wallpaper/palette-matched login screen with Wi-Fi, battery and power controls.
- **Polkit agent** — authentication prompts rendered by the shell.
- **PAM authentication** — face unlock (`howdy` / `fprint` / `visage`) and password support.

### Screenshots & capture

- **Native image editor** — replaces `swappy`: draw, text, shapes, arrows, blur, crop, copy/paste and cut-outs.
- **Screenshot preview** — captures go to the clipboard with an editable thumbnail.
- **OCR & Google Lens** — copy text from a screen region or search it with Lens.
- **QR & barcode scanner** — read codes and copy/open their result.
- **Screen recording** — multiple clip sizes, recording indicator and recording list/shelf.
- **Webcam mirror** — floating camera preview.

### Audio & media

- **Music player & library** — local music queue/library plus MPRIS controls.
- **Per-app volume** — individual application stream volumes.
- **Multi-device output** — play on several output devices simultaneously.
- **10-band system equalizer** — presets and system-wide EQ.
- **Media visualiser** — live audio bars in the bar, dashboard and lock screen.

### Productivity

- **To-do lists** — multiple lists with deadlines, reminders, notes, subtasks, reordering and completion history.
- **Notepad & notes** — plain-text and Markdown notes with a configurable folder.
- **AI search & chat** — launcher `>ai` and sidebar chat with Ollama, Gemini, OpenAI, Anthropic, OpenRouter and compatible providers.
- **Timers, stopwatch & alarms** — countdowns, laps and alarms that ring with the panel closed; focus/pomodoro timer with study ledger.
- **SSH hosts** — connect from `~/.ssh/config` with `>ssh`.
- **Clipboard history** — search, preview image thumbnails and paste back into the previous window with `>clip`.
- **Emoji picker** — launcher emoji search and picker.
- **Calculator, wallpaper, scheme and power actions** built into the launcher.

### Connectivity, devices & system

- **Wi-Fi & Bluetooth device map** — nearby networks/devices as an interactive map; connect or pair directly.
- **Phone integration** — send files, browse storage and mirror Android screens over KDE Connect.
- **Displays page** — arrange monitors and change resolution, refresh rate and scale with automatic revert.
- **Battery & power management** — power-saving profiles per plug state, charge thresholds/history, lid and idle settings, and firmware charge limits where supported.
- **Input settings** — pointer/touchpad speed, scrolling and acceleration.
- **Screen time** — app and site usage by hour/day/week plus per-app battery cost.
- **Updates page** — update the shell and system packages on pacman or dnf with Snapper restore points.
- **Keybinds page & shell assets** — browse/edit keybinds and change logo, GIFs, placeholders and profile picture.
- **Settings search** — search individual options across Nexus.
- **Performance dashboard** — combined resource graph and sortable process list.
- **Notification silencing & history** — allow/silence/discard per-app rules, chat history grouping and do-not-disturb.

### Plugins

Plugins ship with the shell and are toggled in *Nexus → Plugins*, each with its own settings:

- GPU mode switching (`supergfxctl`)
- Shell scheduling/priority rules
- Snowfall and Christmas lights
- Drag-select overlay
- QR/barcode scanner
- Webcam mirror
- Screen time
- Desktop portals via Wormhole (`xdg-desktop-portal` Material 3 dialogs)
- TV/streaming, weather map, night light (`hyprsunset`), game mode and more

### Smaller niceties

- Keep-awake modes (off / prevent sleep / also prevent lock)
- Popups and toasts in any corner
- Toggleable sidebar tabs, full-height sidebar, swipe-back and close-on-leave
- Weather location search and map picker
- Special-workspace switcher and window rules
- Scheme generation from wallpaper or album art, per-wallpaper light/dark modes
- Window rounding, opacity and animation speed controls
- Game mode: disables animations, blur, gaps, shadows and mouse acceleration; pauses visualisers/live wallpapers/polling
- Bluetooth battery in bar popout and widgets
- Dark mode and night-light quick toggles
- VPN quick toggle
- Sound effects (off by default)
- `>b <query>` opens a browser search

---

## Installation

**Supported systems:** Arch Linux and derivatives, Fedora (shell), Hyprland on Wayland. Nix is supported via the flake.

### One-command installer (Arch Linux)

```sh
curl -fsSL https://raw.githubusercontent.com/zer0static/calamity/main/install.sh | bash
```

Or via the bootstrap wrapper:

```sh
curl -fsSL https://raw.githubusercontent.com/zer0static/calamity/main/bootstrap.sh | bash
```

The installer:

- fetches/updates the repo in `~/.local/share/calamity-shell`
- installs missing Arch dependencies and AUR packages automatically when run via curl
- stops running Caelestia/fork shell instances
- removes conflicting shell packages (`caelestia-shell`, `calamity-shell`, and fork variants)
- removes old user configs (`~/.config/quickshell/caelestia`, fork configs and old system configs)
- removes old `Caelestia` shell QML modules while preserving `Caelestia/Ipc` from `caelestia-lib`
- migrates old `~/.config/caelestia/shell.json`, `shell-tokens.json` and `monitors/` to `~/.config/calamity/`
- builds/installs `caelestia-lib` automatically if CMake cannot find it
- builds/installs the Calamity QML plugin and deploys QML to `~/.config/quickshell/calamity`
- makes Calamity the default shell: symlinks old config names (`caelestia`, other forks) to `calamity`, installs `/usr/local/bin/calamity-shell`, and configures Hyprland autostart (`qs -c calamity -d`)

Or clone and run it directly:

```sh
git clone https://github.com/zer0static/calamity.git
cd calamity
./install.sh -y
```

Installer flags: `--qml-only`, `--skip-deps`, `--clean`, `--uninstall`, `--help`.

### Manual installation

Dependencies:

- **Build:** `git cmake ninja pkgconf gcc`, Qt 6.10 (`qt6-base qt6-declarative qt6-shadertools qt6-multimedia qt6-svg qt6-imageformats qt6-wayland`), [`quickshell-git`](https://git.outfoxxed.me/outfoxxed/quickshell), `caelestia-lib` ([source](https://github.com/caelestia-dots/lib) or AUR), [`qt6-m3shapes-git`](https://github.com/soramanew/m3shapes), `libqalculate`, `pipewire`, `aubio`, `taglib`, `libcava`, `lm_sensors`
- **Runtime:** `fish bash python python-pyte wl-clipboard brightnessctl ddcutil networkmanager power-profiles-daemon hyprpicker hyprsunset`, plus fonts `ttf-material-symbols-variable`, `ttf-rubik-vf`, `ttf-cascadia-code-nerd`
- **Optional:** `yay` or `paru` (AUR packages), `polkit`, `tesseract`, `zbar`, `gh`, `hyprland`, `skwd-paper-v2` (Wallpaper Engine), `evolution-data-server`, `kdeconnect`, `sshfs`, `adb`, `scrcpy`, `hyprshutdown`

Build the plugin and deploy QML manually:

```sh
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX=/usr \
  -DINSTALL_QMLDIR=/usr/lib/qt6/qml \
  -DENABLE_MODULES=plugin
cmake --build build
sudo cmake --install build

mkdir -p ~/.config/quickshell/calamity
cp -a assets components daemons modules services utils scripts sddm shell.qml LICENSE \
  ~/.config/quickshell/calamity/
```

Start the shell:

```sh
qs -c calamity -d
```

Reload:

```sh
qs -c calamity kill && qs -c calamity -d
```

### Nix

```sh
nix run github:zer0static/calamity#with-cli
```

Home Manager module:

```nix
programs.calamity.enable = true;
```

### Updating

Re-run the installer (`curl ... | bash`, `./install.sh`, or `./bootstrap.sh`). With Nix, update the flake input and rebuild.

---

## Usage

### Autostart and global shortcuts

Add autostart and global shortcuts to your Hyprland Lua config:

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -c calamity -d")
end)

hl.bind("SUPER + Space", hl.dsp.global("calamity:launcher"))
hl.bind("SUPER + D", hl.dsp.global("calamity:dashboard"))
hl.bind("SUPER + S", hl.dsp.global("calamity:nexus"))
hl.bind("SUPER + N", hl.dsp.global("calamity:sidebar"))
hl.bind("SUPER + M", hl.dsp.global("calamity:utilities"))
hl.bind("SUPER + L", hl.dsp.global("calamity:lock"))
hl.bind("SUPER + V", hl.dsp.global("calamity:clipboard"))
hl.bind("SUPER + E", hl.dsp.global("calamity:emoji"))
hl.bind("SUPER + A", hl.dsp.global("calamity:packages"))
hl.bind("SUPER + P", hl.dsp.global("calamity:scaleUp"))
hl.bind("SUPER + SHIFT + P", hl.dsp.global("calamity:scaleDown"))
hl.bind("SUPER + F", hl.dsp.global("calamity:overview"))
```

Custom shortcut names exposed by the shell include:

`packages`, `scaleUp`, `scaleDown`, `scaleReset`, `nexus`, `dashboard`, `session`, `launcher`, `sidebar`, `utilities`, `overview`, `overviewOpen`, `overviewClose`, `clipboard`, `emoji`, `ocr`, `qrscan`, `todoPopout`, `notepadPopout`, `notifPopoutOpen`, `notifPopoutClose`, `gameMode`, `idleInhibitor`, `brightnessUp`, `brightnessDown`, `volumeUp`, `volumeDown`, `mute`, `mediaToggle`, `mediaNext`, `mediaPrev`, `wallpaper`, and more.

### Configuration

Global shell config lives in `~/.config/calamity/shell.json` and token overrides in `~/.config/calamity/shell-tokens.json`. Per-monitor overrides live in `~/.config/calamity/monitors/<monitor>/shell.json` and `shell-tokens.json`.

Useful keys for Calamity features:

```json
{
    "appearance": {
        "scale": 1.0,
        "blur": {
            "strength": 8,
            "passes": 1
        }
    },
    "dashboard": {
        "showGithub": true,
        "placement": {
            "anchor": "auto",
            "offsetX": 0,
            "offsetY": 0
        }
    },
    "general": {
        "aurHelper": "yay",
        "github": {
            "username": "",
            "token": ""
        }
    }
}
```

Panel `placement` objects (`bar`, `dashboard`, `launcher`, `notifs`, `osd`, `session`, `sidebar`, `utilities`) accept:

- `anchor`: `auto`, `top-start`, `top-center`, `top-end`, `middle-start`, `middle-center`, `middle-end`, `bottom-start`, `bottom-center`, `bottom-end`
- `offsetX` / `offsetY`: integer pixel offsets

### IPC

The shell exposes IPC targets for scripting:

```sh
qs -c calamity ipc call appearance increase
qs -c calamity ipc call appearance setScale 1.1
qs -c calamity ipc call appearance reset

qs -c calamity ipc call blur strength
qs -c calamity ipc call blur setStrength 12
qs -c calamity ipc call blur setPasses 2

qs -c calamity ipc call panel move dashboard 20 10
qs -c calamity ipc call panel setAnchor sidebar middle-end
qs -c calamity ipc call panel reset osd

qs -c calamity ipc call packageManager open
qs -c calamity ipc call packageManager toggle
qs -c calamity ipc call drawers toggle launcher
```

### Wallpapers and profile picture

- Profile picture for the dashboard is read from `~/.face` (set it by clicking the avatar or symlinking an image).
- Wallpapers are read from `~/Pictures/Wallpapers` by default; change `paths.wallpapersDir` in `~/.config/caelestia/config.json` (the Caelestia library config path) if needed.
- Set wallpapers from the launcher with `>wallpaper` or from *Nexus → Wallpaper & style*.

---

## Credits

- **[Caelestia](https://github.com/caelestia-dots/shell)** by [@soramanew](https://github.com/soramanew) and contributors — the original shell foundation.
- **[Quickshell](https://quickshell.outfoxxed.me)** by [@outfoxxed](https://github.com/outfoxxed) — the QML shell toolkit.
- **[caelestia-dots/lib](https://github.com/caelestia-dots/lib)** and **[caelestia-dots/cli](https://github.com/caelestia-dots/cli)** — shared C++ library and CLI.
- **[M3Shapes](https://github.com/soramanew/m3shapes)** — Material 3 shape rendering.
- **Material Symbols**, **Rubik**, **Google Sans Flex**, **Cascadia Code Nerd Font** — fonts and icons.
- **[Hyprland](https://hypr.land)** — Wayland compositor.
- **Tabler Icons** (MIT) and **Simple Icons** (CC0) for additional icons.

## License

GPL-3.0, inherited from [Caelestia](https://github.com/caelestia-dots/shell).
