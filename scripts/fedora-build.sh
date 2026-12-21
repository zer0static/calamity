# shellcheck shell=bash
#
# fedora-build.sh — the dependencies Fedora's repos and COPRs do not carry,
# built or fetched here instead. Sourced by deps-check.sh, and by the dotfiles
# installer (install-deps.sh in cykler-caelestia/dotfiles) from this checkout.
#
# On Arch these come from the AUR or the repos. Fedora has nothing for them:
#
#   m3shapes        a QML module the shell imports; not packaged anywhere
#   libcava         Fedora's cava is the program only, no library and no .pc,
#                   so the plugin's pkg-config check fails without this
#   symbols font    Material Symbols Rounded, which draws every icon; Fedora's
#                   material-icons-fonts is the older, different set
#   gpu-screen-recorder  what `calamity record` runs; only in personal COPRs
#
# caelestia-lib and the cli are built from cykler-caelestia/lib and /cli by the
# dotfiles' install-deps.sh, on Fedora and Arch alike.
#
# Each builds from a pinned version into a scratch directory and installs into
# the same places the shell itself does (/usr for the libraries, so Qt and
# pkg-config find them without extra configuration). Every function is safe to
# run again: it rebuilds and reinstalls over the top.

CALAMITY_M3SHAPES_URL=https://github.com/soramanew/m3shapes.git
CALAMITY_LIBCAVA_VER=1.0.0
CALAMITY_LIBCAVA_URL=https://github.com/LukashonakV/cava/archive/$CALAMITY_LIBCAVA_VER.tar.gz
CALAMITY_SYMBOLS_URL='https://github.com/google/material-design-icons/raw/master/variablefont/MaterialSymbolsRounded%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf'
CALAMITY_FONT_DIR=/usr/local/share/fonts/cykler-caelestia
CALAMITY_GSR_VER=6.2.1
CALAMITY_GSR_URL=https://dec05eba.com/snapshot/gpu-screen-recorder.git.$CALAMITY_GSR_VER.tar.gz

# What the builds below need from the repos. The installer installs these
# along with everything else, so the builds themselves never call dnf.
CALAMITY_FEDORA_BUILD_DEPS=(
    gcc-c++ meson pkgconf-pkg-config
    fftw-devel iniparser-devel alsa-lib-devel pulseaudio-libs-devel
    python3-pip
    # gpu-screen-recorder
    libavcodec-free-devel libavformat-free-devel libavutil-free-devel
    libswresample-free-devel libavfilter-free-devel libglvnd-devel
    libXcomposite-devel libXrandr-devel libXfixes-devel libXdamage-devel
    libX11-devel libva-devel libdrm-devel libcap-devel wayland-devel
    dbus-devel libjpeg-turbo-devel vulkan-headers
)

_calamity_tmp() {
    mktemp -d "${TMPDIR:-/tmp}/cykler-caelestia-build.XXXXXX"
}

calamity_fedora_m3shapes_installed() {
    [[ -f /usr/lib64/qt6/qml/M3Shapes/qmldir || -f /usr/lib/qt6/qml/M3Shapes/qmldir ]]
}

calamity_fedora_build_m3shapes() {
    local tmp
    tmp=$(_calamity_tmp)
    echo "==> Building m3shapes"
    (
        set -e
        git clone --depth 1 "$CALAMITY_M3SHAPES_URL" "$tmp/m3shapes"
        cd "$tmp/m3shapes"
        cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_INSTALL_PREFIX=/
        cmake --build build
        sudo cmake --install build
    )
    local rc=$?
    rm -rf "$tmp"
    return $rc
}

calamity_fedora_libcava_installed() {
    pkg-config --exists libcava 2>/dev/null || pkg-config --exists cava 2>/dev/null
}

# Only the inputs the shell's visualiser can use: PipeWire, with Pulse and ALSA
# as fallbacks. Leaving the rest out (sndio, jack, portaudio, sdl, ncurses) means
# fewer libraries that can change soname under it later, which is what keeps
# breaking the AUR build. See scripts/deps-check.sh.
calamity_fedora_build_libcava() {
    local tmp
    tmp=$(_calamity_tmp)
    echo "==> Building libcava $CALAMITY_LIBCAVA_VER"
    (
        set -e
        curl -fsSL "$CALAMITY_LIBCAVA_URL" | tar -xz -C "$tmp"
        cd "$tmp/cava-$CALAMITY_LIBCAVA_VER"
        meson setup build --prefix=/usr --buildtype=release \
            -Dcava_font=false -Dbuild_target=lib \
            -Dinput_pipewire=enabled -Dinput_pulse=enabled -Dinput_alsa=enabled \
            -Dinput_sndio=disabled -Dinput_jack=disabled -Dinput_portaudio=disabled -Dinput_oss=disabled \
            -Doutput_sdl=disabled -Doutput_sdl_glsl=disabled -Doutput_ncurses=disabled \
            -Dasan=disabled -Dtsan=disabled -Dubsan=disabled
        meson compile -C build
        sudo meson install -C build
        sudo ldconfig
    )
    local rc=$?
    rm -rf "$tmp"
    return $rc
}

calamity_fedora_symbols_installed() {
    # not piped into grep -q: under pipefail fc-list dies of SIGPIPE when grep
    # stops reading, and the font reads as missing every run
    [[ -n $(fc-list "Material Symbols Rounded" family 2>/dev/null) ]]
}

# System-wide rather than ~/.local/share/fonts, so the login screen (which runs
# as its own user) draws its icons too.
calamity_fedora_fetch_symbols() {
    local tmp
    tmp=$(_calamity_tmp)
    echo "==> Fetching the Material Symbols Rounded font"
    (
        set -e
        curl -fsSL -o "$tmp/MaterialSymbolsRounded.ttf" "$CALAMITY_SYMBOLS_URL"
        sudo install -Dm644 "$tmp/MaterialSymbolsRounded.ttf" "$CALAMITY_FONT_DIR/MaterialSymbolsRounded.ttf"
        sudo fc-cache -f "$CALAMITY_FONT_DIR" >/dev/null
    )
    local rc=$?
    rm -rf "$tmp"
    return $rc
}

calamity_fedora_gsr_installed() {
    command -v gpu-screen-recorder >/dev/null 2>&1
}

# Its install script sets cap_sys_admin on gsr-kms-server, as the Arch package
# does, so recording a monitor doesn't ask for a password each time.
calamity_fedora_build_gsr() {
    local tmp
    tmp=$(_calamity_tmp)
    echo "==> Building gpu-screen-recorder $CALAMITY_GSR_VER"
    (
        set -e
        curl -fsSL "$CALAMITY_GSR_URL" | tar -xz -C "$tmp"
        cd "$tmp"
        meson setup build --prefix=/usr --buildtype=release -Dsystemd=true
        meson compile -C build
        sudo meson install -C build
    )
    local rc=$?
    rm -rf "$tmp"
    return $rc
}

# All of them, skipping what is already there unless told to redo it.
#   calamity_fedora_build_all [--force]
calamity_fedora_build_all() {
    local force=false failed=()
    [[ ${1-} == --force ]] && force=true
    if $force || ! calamity_fedora_m3shapes_installed; then
        calamity_fedora_build_m3shapes || failed+=(m3shapes)
    fi
    if $force || ! calamity_fedora_libcava_installed; then
        calamity_fedora_build_libcava || failed+=(libcava)
    fi
    if $force || ! calamity_fedora_symbols_installed; then
        calamity_fedora_fetch_symbols || failed+=("Material Symbols font")
    fi
    if $force || ! calamity_fedora_gsr_installed; then
        calamity_fedora_build_gsr || failed+=(gpu-screen-recorder)
    fi
    if (( ${#failed[@]} )); then
        echo "==> These did not build: ${failed[*]}" >&2
        return 1
    fi
    return 0
}
