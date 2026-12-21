#!/usr/bin/env bash
# Calamity Shell installer — builds the C++ QML plugin, installs it, deploys the QML shell
# to ~/.config/quickshell/calamity and replaces upstream Caelestia / other forks.
# Works from a clone or piped via curl:
#   curl -fsSL https://raw.githubusercontent.com/zer0static/calamity/main/install.sh | bash
set -Eeuo pipefail

REPO_URL="${CALAMITY_REPO_URL:-https://github.com/zer0static/calamity.git}"
SRC_DIR="${CALAMITY_SRC_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/calamity-shell}"
_src="${BASH_SOURCE[0]:-}"
SCRIPT_DIR=""
if [ -n "$_src" ] && [ -f "$_src" ]; then
    SCRIPT_DIR="$(cd -- "$(dirname -- "$_src")" && pwd -P)"
fi
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
QS_DEST="$CONFIG_HOME/quickshell/calamity"
BUILD_DIR="$CACHE_HOME/calamity/shell-build"
QML_ROOT=""
QML_DIRS=(assets components daemons modules services utils scripts sddm)
QML_FILES=(shell.qml LICENSE)
ASSUME_YES=0
SKIP_DEPS=0
CLEAN_BUILD=0
QML_ONLY=0
UNINSTALL=0
SUDO=""

log() { printf '\033[1;32m[+]\033[0m %s\n' "$*"; }
info() { printf '\033[1;34m[*]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
die() { printf '\033[1;31m[-]\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'USAGE'
Usage: ./install.sh [options]

  -y, --yes        Don't prompt; install missing Arch dependencies automatically
      --skip-deps  Skip dependency checks/installation
      --qml-only   Only copy the QML shell to ~/.config/quickshell/calamity
      --clean      Remove the cached CMake build directory before configuring
      --uninstall  Remove the shell config and QML plugin
  -h, --help       Show this help

Running it via curl automatically installs missing Arch dependencies.

Manual dependencies are listed in the README. Arch Linux dependencies can be installed
automatically with --yes (official packages via pacman, AUR packages via yay or paru).
USAGE
}

while [ $# -gt 0 ]; do
    case "$1" in
        -y|--yes) ASSUME_YES=1 ;;
        --skip-deps) SKIP_DEPS=1 ;;
        --qml-only) QML_ONLY=1 ;;
        --clean) CLEAN_BUILD=1 ;;
        --uninstall) UNINSTALL=1 ;;
        -h|--help) usage; exit 0 ;;
        *) die "Unknown option: $1 (try --help)" ;;
    esac
    shift
done

[ "${EUID:-$(id -u)}" -ne 0 ] || die "Do not run as root; the script uses sudo/doas where needed."
if command -v sudo >/dev/null 2>&1; then SUDO=sudo
elif command -v doas >/dev/null 2>&1; then SUDO=doas
else die "sudo or doas is required to install the QML plugin."; fi
# Piped/curl installs can't prompt; behave as --yes automatically.
[ -t 0 ] || ASSUME_YES=1

QML_ROOT="$(qtpaths6 --query QT_INSTALL_QML 2>/dev/null || true)"
[ -n "$QML_ROOT" ] || QML_ROOT="/usr/lib/qt6/qml"

if [ "$UNINSTALL" -eq 1 ]; then
    log "Removing $QS_DEST"
    rm -rf "$QS_DEST"
    if [ -d "$QML_ROOT/Calamity" ]; then
        log "Removing $QML_ROOT/Calamity"
        "$SUDO" rm -rf "$QML_ROOT/Calamity"
    fi
    log "Uninstalled."
    exit 0
fi

# If piped via curl (or not run from the repo), fetch/update the repo automatically.
if [ -z "$SCRIPT_DIR" ] || [ ! -f "$SCRIPT_DIR/shell.qml" ] || [ ! -f "$SCRIPT_DIR/CMakeLists.txt" ]; then
    command -v git >/dev/null 2>&1 || die "git is required to fetch Calamity Shell."
    if [ -d "$SRC_DIR/.git" ]; then
        info "Updating Calamity Shell source in $SRC_DIR..."
        git -C "$SRC_DIR" pull --ff-only || warn "Could not update $SRC_DIR; continuing with existing checkout."
    else
        info "Cloning Calamity Shell into $SRC_DIR..."
        mkdir -p "$(dirname "$SRC_DIR")"
        git clone "$REPO_URL" "$SRC_DIR"
    fi
    SCRIPT_DIR="$SRC_DIR"
fi

# Replace upstream Caelestia and other forks so only Calamity remains.
remove_conflicts() {
    local cfg pkg name entry config_dir qs_conf qml_root

    # Stop running shell instances (upstream, forks and old Calamity).
    if command -v qs >/dev/null 2>&1; then
        for name in caelestia cykler-caelestia vacuited midnight-shell calamity; do
            qs -c "$name" kill >/dev/null 2>&1 || true
        done
    fi
    pkill -x qs >/dev/null 2>&1 || true

    # Remove conflicting Arch shell packages (keep caelestia-lib / the CLI).
    if command -v pacman >/dev/null 2>&1; then
        pkgs=()
        while IFS= read -r pkg; do
            case "$pkg" in
                caelestia-shell|caelestia-shell-git|calamity-shell|calamity-shell-git|cykler-caelestia-shell|cykler-caelestia-shell-git|vacuited-shell|vacuited-shell-git|midnight-shell)
                    pkgs+=("$pkg") ;;
            esac
        done < <(pacman -Qq 2>/dev/null || true)
        if [ ${#pkgs[@]} -gt 0 ]; then
            info "Removing conflicting shell packages: ${pkgs[*]}"
            "$SUDO" pacman -R --noconfirm "${pkgs[@]}" || warn "Could not remove conflicting package(s): ${pkgs[*]}"
        fi
    fi

    # Migrate the old upstream shell config to ~/.config/calamity if needed.
    if [ -d "$CONFIG_HOME/caelestia" ]; then
        mkdir -p "$CONFIG_HOME/calamity"
        for cfg in shell.json shell-tokens.json; do
            if [ -f "$CONFIG_HOME/caelestia/$cfg" ] && [ ! -f "$CONFIG_HOME/calamity/$cfg" ]; then
                cp -a "$CONFIG_HOME/caelestia/$cfg" "$CONFIG_HOME/calamity/$cfg"
                info "Migrated ~/.config/caelestia/$cfg to ~/.config/calamity/$cfg"
            fi
        done
        if [ -d "$CONFIG_HOME/caelestia/monitors" ] && [ ! -e "$CONFIG_HOME/calamity/monitors" ]; then
            cp -a "$CONFIG_HOME/caelestia/monitors" "$CONFIG_HOME/calamity/monitors"
        fi
    fi

    # Remove old user shell configs from upstream and forks.
    for name in caelestia cykler-caelestia vacuited midnight-shell vacuited-shell; do
        for config_dir in "$CONFIG_HOME/quickshell/$name" "$CONFIG_HOME/quickshell/$name.bak"*; do
            [ -e "$config_dir" ] || [ -L "$config_dir" ] || continue
            info "Removing old shell config: $config_dir"
            rm -rf "$config_dir"
        done
    done

    # Remove old system config directories from packaged upstream/forks.
    for config_dir in /etc/xdg/quickshell/caelestia /etc/xdg/quickshell/cykler-caelestia /etc/xdg/quickshell/vacuited /usr/local/etc/xdg/quickshell/caelestia /usr/local/etc/xdg/quickshell/cykler-caelestia /usr/local/etc/xdg/quickshell/vacuited; do
        if [ -d "$config_dir" ]; then
            info "Removing old system config: $config_dir"
            "$SUDO" rm -rf "$config_dir"
        fi
    done

    # Remove old shell QML modules. caelestia-lib owns Caelestia/Ipc, so keep that module.
    for qml_root in "$QML_ROOT" /usr/lib/qt6/qml /usr/lib64/qt6/qml /usr/local/lib/qt6/qml; do
        [ -d "$qml_root" ] || continue
        if [ -d "$qml_root/Caelestia" ]; then
            info "Removing old Caelestia shell modules from $qml_root/Caelestia (keeping Ipc)"
            for entry in "$qml_root/Caelestia"/* "$qml_root/Caelestia"/.[!.]*; do
                [ -e "$entry" ] || continue
                [ "$(basename "$entry")" = "Ipc" ] && continue
                "$SUDO" rm -rf "$entry"
            done
        fi
        if [ -d "$qml_root/Calamity" ]; then
            info "Removing previous Calamity QML plugin from $qml_root/Calamity"
            "$SUDO" rm -rf "$qml_root/Calamity"
        fi
        for old_dir in "$qml_root/CyklerCaelestia" "$qml_root/Vacuited" "$qml_root/MiDnight"; do
            [ -d "$old_dir" ] && "$SUDO" rm -rf "$old_dir"
        done
    done

    # Remove legacy fork plugin library directories.
    for config_dir in /usr/lib/calamity /usr/lib64/calamity; do
        if [ -d "$config_dir" ]; then
            info "Removing legacy plugin directory: $config_dir"
            "$SUDO" rm -rf "$config_dir"
        fi
    done
}

# Prevent a partial failure from leaving a broken build; see ensure_caelestia_lib below.
caelestia_lib_present() {
    local p
    for p in /usr/lib/cmake/caelestia/caelestiaConfig.cmake \
             /usr/lib64/cmake/caelestia/caelestiaConfig.cmake \
             /usr/local/lib/cmake/caelestia/caelestiaConfig.cmake \
             /usr/share/cmake/caelestia/caelestiaConfig.cmake; do
        [ -f "$p" ] && return 0
    done
    return 1
}

ensure_caelestia_lib() {
    caelestia_lib_present && return 0
    command -v git >/dev/null 2>&1 || die "git is required to build caelestia-lib."
    command -v cmake >/dev/null 2>&1 || die "cmake is required to build caelestia-lib."
    command -v ninja >/dev/null 2>&1 || die "ninja is required to build caelestia-lib."
    local lib_url="${CALAMITY_LIB_URL:-https://github.com/cykler-caelestia/lib.git}"
    local lib_rev="${CALAMITY_LIB_REV:-4b30efa6a40e8e3268d3980a992ffa9aae1a880e}"
    local lib_src="$CACHE_HOME/calamity/caelestia-lib-src"
    local lib_build="$CACHE_HOME/calamity/caelestia-lib-build"
    info "caelestia-lib not found; building it from source..."
    if [ -d "$lib_src/.git" ]; then
        git -C "$lib_src" fetch --tags origin >/dev/null 2>&1 || true
    else
        mkdir -p "$(dirname "$lib_src")"
        git clone "$lib_url" "$lib_src"
    fi
    if [ -n "$lib_rev" ]; then
        if ! git -C "$lib_src" checkout --detach "$lib_rev" >/dev/null 2>&1; then
            git -C "$lib_src" fetch origin "$lib_rev" >/dev/null 2>&1 || true
            git -C "$lib_src" checkout --detach "$lib_rev" >/dev/null 2>&1 || \
                warn "Could not check out caelestia-lib revision $lib_rev; using current checkout."
        fi
    fi
    local rev
    rev="$(git -C "$lib_src" rev-parse HEAD 2>/dev/null || printf unknown)"
    rm -rf "$lib_build"
    if ! cmake -S "$lib_src" -B "$lib_build" -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DINSTALL_QMLDIR="$QML_ROOT" \
        -DVERSION=0.1.0 \
        -DGIT_REVISION="$rev" \
        -DDISTRIBUTOR="calamity-installer"; then
        die "Failed to configure caelestia-lib. Install its build dependencies (qt6-base qt6-declarative qt6-wayland ffmpeg wayland-protocols wayland tomlplusplus) and retry."
    fi
    cmake --build "$lib_build" -j "$(nproc)"
    "$SUDO" cmake --install "$lib_build"
    info "Installed caelestia-lib to /usr."
}

if command -v pacman >/dev/null 2>&1 && [ "$SKIP_DEPS" -eq 0 ] && [ "$QML_ONLY" -eq 0 ]; then
    PAC_DEPS=(git cmake ninja pkgconf gcc base-devel qt6-base qt6-declarative qt6-shadertools qt6-multimedia qt6-multimedia-ffmpeg qt6-svg qt6-imageformats qt6-wayland qt6-5compat libqalculate pipewire libpipewire ffmpeg wayland wayland-protocols tomlplusplus aubio taglib lm_sensors fish bash python python-pyte wl-clipboard hyprland brightnessctl ddcutil networkmanager power-profiles-daemon)
    AUR_DEPS=(quickshell-git qt6-m3shapes-git libcava caelestia-lib)
    missing_pac=()
    for pkg in "${PAC_DEPS[@]}"; do
        if ! pacman -Qq "$pkg" >/dev/null 2>&1 && ! pacman -Qgq "$pkg" >/dev/null 2>&1; then
            missing_pac+=("$pkg")
        fi
    done
    if [ ${#missing_pac[@]} -gt 0 ]; then
        if [ "$ASSUME_YES" -eq 1 ]; then
            info "Installing Arch dependencies: ${missing_pac[*]}"
            "$SUDO" pacman -S --needed --noconfirm "${missing_pac[@]}"
        else
            warn "Missing packages: ${missing_pac[*]}"
            warn "Install them, or re-run with --yes to install automatically."
        fi
    fi
    if [ "$ASSUME_YES" -eq 1 ]; then
        helper=""
        for h in paru yay; do command -v "$h" >/dev/null 2>&1 && helper="$h" && break; done
        if [ -z "$helper" ]; then
            info "No AUR helper found; bootstrapping yay-bin..."
            command -v makepkg >/dev/null 2>&1 || "$SUDO" pacman -S --needed --noconfirm base-devel
            yay_tmp="$(mktemp -d)"
            if git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$yay_tmp/yay-bin" && \
                (cd "$yay_tmp/yay-bin" && makepkg -si --noconfirm); then
                helper="$(command -v yay || true)"
            else
                warn "Could not bootstrap yay-bin."
            fi
            rm -rf "$yay_tmp"
        fi
        if [ -n "$helper" ]; then
            for pkg in "${AUR_DEPS[@]}"; do
                "$helper" -S --needed --noconfirm "$pkg" || warn "Could not install AUR package '$pkg' — install it manually if needed."
            done
        else
            warn "No AUR helper (paru/yay) found; install manually: ${AUR_DEPS[*]}"
        fi
    fi
fi

remove_conflicts

if [ "$QML_ONLY" -eq 0 ]; then
    for cmd in cmake ninja pkg-config; do
        command -v "$cmd" >/dev/null 2>&1 || die "Missing build tool '$cmd'. Install dependencies (see README)."
    done

    ensure_caelestia_lib

    if [ "$CLEAN_BUILD" -eq 1 ]; then rm -rf "$BUILD_DIR"; fi
    mkdir -p "$BUILD_DIR"
    shell_rev="$(git -C "$SCRIPT_DIR" rev-parse HEAD 2>/dev/null || printf unknown)"
    info "Configuring Calamity shell plugin..."
    cmake -S "$SCRIPT_DIR" -B "$BUILD_DIR" -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DINSTALL_QMLDIR="$QML_ROOT" \
        -DENABLE_MODULES=plugin \
        -DVERSION="${CALAMITY_VERSION:-1.0.0}" \
        -DGIT_REVISION="$shell_rev" \
        -DDISTRIBUTOR="calamity-installer"
    info "Building..."
    cmake --build "$BUILD_DIR" -j "$(nproc)"
    info "Installing QML plugin to $QML_ROOT (requires privileges)..."
    "$SUDO" cmake --install "$BUILD_DIR"
fi

configure_default_and_autostart() {
    local qsdir="$CONFIG_HOME/quickshell"
    local hypr_dir="$CONFIG_HOME/hypr"
    local lua="$hypr_dir/hyprland.lua"
    local conf="$hypr_dir/hyprland.conf"

    # Make old config names resolve to Calamity so existing CLIs and autostart entries
    # targeting upstream Caelestia or other forks launch Calamity by default.
    if [ -d "$qsdir" ]; then
        for name in caelestia cykler-caelestia vacuited midnight-shell vacuited-shell; do
            if [ "$qsdir/$name" != "$QS_DEST" ]; then
                rm -rf "$qsdir/$name"
                ln -s calamity "$qsdir/$name" 2>/dev/null || true
            fi
        done
    fi

    # Provide a system-wide launcher for the default Calamity shell.
    if [ -d /usr/local/bin ] || "$SUDO" mkdir -p /usr/local/bin 2>/dev/null; then
        printf '#!/bin/sh\nexec qs -c calamity "$@"\n' | "$SUDO" tee /usr/local/bin/calamity-shell >/dev/null
        "$SUDO" chmod 755 /usr/local/bin/calamity-shell
    fi

    mkdir -p "$hypr_dir"

    patch_hypr_file() {
        python3 - "$1" "$2" <<'PYPATCH'
import re, sys
path, kind = sys.argv[1], sys.argv[2]
try:
    s = open(path).read()
except OSError:
    s = ""

if kind == "lua":
    s = re.sub(r'\n?-- >>> calamity shell autostart >>>.*?-- <<< calamity shell autostart <<<\n?', '\n', s, flags=re.S)
    s = re.sub(r'caelestia\s+shell\s+(?:start\s+)?-d', 'qs -c calamity -d', s)
    s = re.sub(r'calamity\s+shell\s+(?:start\s+)?-d', 'qs -c calamity -d', s)
    for old in ("qs -c caelestia", "qs -c cykler-caelestia", "qs -c vacuited", "qs -c midnight-shell", "qs -c vacuited-shell"):
        s = s.replace(old, "qs -c calamity")
    if "qs -c calamity -d" not in s:
        block = ('\n-- >>> calamity shell autostart >>>\n'
                 'hl.on("hyprland.start", function()\n'
                 '    hl.exec_cmd("qs -c calamity -d")\n'
                 'end)\n'
                 '-- <<< calamity shell autostart <<<\n')
        s = s.rstrip() + block
else:
    s = re.sub(r'\n?# >>> calamity shell autostart >>>.*?# <<< calamity shell autostart <<<\n?', '\n', s, flags=re.S)
    s = re.sub(r'caelestia\s+shell\s+(?:start\s+)?-d', 'qs -c calamity -d', s)
    s = re.sub(r'calamity\s+shell\s+(?:start\s+)?-d', 'qs -c calamity -d', s)
    for old in ("qs -c caelestia", "qs -c cykler-caelestia", "qs -c vacuited", "qs -c midnight-shell", "qs -c vacuited-shell"):
        s = s.replace(old, "qs -c calamity")
    if "qs -c calamity -d" not in s:
        block = ('\n# >>> calamity shell autostart >>>\n'
                 'exec-once = qs -c calamity -d\n'
                 '# <<< calamity shell autostart <<<\n')
        s = s.rstrip() + block
open(path, "w").write(s)
PYPATCH
    }

    if [ -f "$lua" ]; then
        patch_hypr_file "$lua" lua
    elif [ -f "$conf" ]; then
        patch_hypr_file "$conf" conf
    else
        patch_hypr_file "$conf" conf
    fi

    # Also update old autostart lines in split Hyprland configs if present.
    while IFS= read -r -d '' f; do
        if [ "$f" = "$lua" ] || [ "$f" = "$conf" ]; then continue; fi
        if grep -qE 'caelestia[[:space:]]+shell|qs[[:space:]]+-c[[:space:]]+(caelestia|cykler-caelestia|vacuited|midnight-shell)' "$f" 2>/dev/null; then
            case "$f" in
                *.lua) patch_hypr_file "$f" lua ;;
                *) patch_hypr_file "$f" conf ;;
            esac
        fi
    done < <(find "$hypr_dir" -type f \( -name '*.lua' -o -name '*.conf' \) -print0 2>/dev/null)

    info "Configured Hyprland autostart: qs -c calamity -d"
}

if [ -e "$QS_DEST" ] && [ "$(readlink -f "$QS_DEST" 2>/dev/null || true)" = "$SCRIPT_DIR" ]; then
    info "$QS_DEST already points at this checkout; skipping copy."
else
    info "Deploying QML shell to $QS_DEST..."
    backup=""
    if [ -d "$QS_DEST" ] && [ ! -L "$QS_DEST" ]; then
        backup="${QS_DEST}.bak.$(date +%Y%m%d-%H%M%S)"
        cp -a "$QS_DEST" "$backup"
    fi
    rm -rf "$QS_DEST"
    mkdir -p "$QS_DEST"
    for item in "${QML_DIRS[@]}" "${QML_FILES[@]}"; do
        [ -e "$SCRIPT_DIR/$item" ] || continue
        cp -a "$SCRIPT_DIR/$item" "$QS_DEST/$item"
    done
    find "$QS_DEST" -type d -name '__pycache__' -prune -exec rm -rf {} + 2>/dev/null || true
    [ -n "$backup" ] && info "Previous shell config backed up to $backup"
fi

configure_default_and_autostart

log "Calamity Shell installed."
cat <<EOF

Start the shell:
    qs -c calamity -d

Reload it:
    qs -c calamity kill && qs -c calamity -d

Calamity is now the default Quickshell config and Hyprland autostart entry.
If your Hyprland config is generated elsewhere, make sure it includes:
    hl.on("hyprland.start", function()
        hl.exec_cmd("qs -c calamity -d")
    end)

EOF
