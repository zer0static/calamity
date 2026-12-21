#!/usr/bin/env bash
# Calamity Shell installer — builds the C++ QML plugin, installs it, and deploys the QML shell
# to ~/.config/quickshell/calamity. Run from a clone of the repository.
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
QS_DEST="$CONFIG_HOME/quickshell/calamity"
BUILD_DIR="$CACHE_HOME/calamity/shell-build"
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

if [ "$UNINSTALL" -eq 1 ]; then
    log "Removing $QS_DEST"
    rm -rf "$QS_DEST"
    qmlroot="$(qtpaths6 --query QT_INSTALL_QML 2>/dev/null || printf /usr/lib/qt6/qml)"
    if [ -d "$qmlroot/Calamity" ]; then
        log "Removing $qmlroot/Calamity"
        "$SUDO" rm -rf "$qmlroot/Calamity"
    fi
    log "Uninstalled."
    exit 0
fi

if [ ! -f "$SCRIPT_DIR/shell.qml" ] || [ ! -f "$SCRIPT_DIR/CMakeLists.txt" ]; then
    die "Run this script from inside the Calamity shell repository."
fi

if command -v pacman >/dev/null 2>&1 && [ "$SKIP_DEPS" -eq 0 ] && [ "$QML_ONLY" -eq 0 ]; then
    PAC_DEPS=(git cmake ninja pkgconf gcc qt6-base qt6-declarative qt6-shadertools qt6-multimedia qt6-multimedia-ffmpeg qt6-svg qt6-imageformats qt6-wayland qt6-5compat libqalculate pipewire aubio taglib lm_sensors fish bash python python-pyte wl-clipboard hyprland brightnessctl ddcutil networkmanager power-profiles-daemon)
    AUR_DEPS=(quickshell-git qt6-m3shapes-git libcava caelestia-lib)
    missing_pac=()
    for pkg in "${PAC_DEPS[@]}"; do
        pacman -Qq "$pkg" >/dev/null 2>&1 || missing_pac+=("$pkg")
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
    helper=""
    for h in paru yay; do command -v "$h" >/dev/null 2>&1 && helper="$h" && break; done
    if [ "$ASSUME_YES" -eq 1 ]; then
        if [ -n "$helper" ]; then
            for pkg in "${AUR_DEPS[@]}"; do
                "$helper" -S --needed --noconfirm "$pkg" || warn "Could not install AUR package '$pkg' — install it manually if needed."
            done
        else
            warn "No AUR helper (paru/yay) found; install manually: ${AUR_DEPS[*]}"
        fi
    fi
fi

if [ "$QML_ONLY" -eq 0 ]; then
    for cmd in cmake ninja pkg-config; do
        command -v "$cmd" >/dev/null 2>&1 || die "Missing build tool '$cmd'. Install dependencies (see README)."
    done
    QML_ROOT="$(qtpaths6 --query QT_INSTALL_QML 2>/dev/null || true)"
    [ -n "$QML_ROOT" ] || QML_ROOT="/usr/lib/qt6/qml"

    if [ "$CLEAN_BUILD" -eq 1 ]; then rm -rf "$BUILD_DIR"; fi
    mkdir -p "$BUILD_DIR"
    info "Configuring Calamity shell plugin..."
    cmake -S "$SCRIPT_DIR" -B "$BUILD_DIR" -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DINSTALL_QMLDIR="$QML_ROOT" \
        -DENABLE_MODULES=plugin
    info "Building..."
    cmake --build "$BUILD_DIR" -j "$(nproc)"
    info "Installing QML plugin to $QML_ROOT (requires privileges)..."
    "$SUDO" cmake --install "$BUILD_DIR"
fi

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

log "Calamity Shell installed."
cat <<EOF

Start the shell:
    qs -c calamity -d

Reload it:
    qs -c calamity kill && qs -c calamity -d

Add autostart to your Hyprland Lua config:
    hl.on("hyprland.start", function()
        hl.exec_cmd("qs -c calamity -d")
    end)

EOF
