#!/usr/bin/env bash
# Clone/update Calamity Shell and run its installer.
#   curl -fsSL https://raw.githubusercontent.com/zer0static/caelestia-shell/main/bootstrap.sh | bash
set -euo pipefail

REPO_URL="${CALAMITY_REPO_URL:-https://github.com/zer0static/caelestia-shell.git}"
SRC_DIR="${CALAMITY_SRC_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/calamity-shell}"

if ! command -v git >/dev/null 2>&1; then
    echo "git is required to install Calamity Shell." >&2
    exit 1
fi

if [ -d "$SRC_DIR/.git" ]; then
    echo "Updating $SRC_DIR..."
    git -C "$SRC_DIR" pull --ff-only
else
    echo "Cloning Calamity Shell into $SRC_DIR..."
    mkdir -p "$(dirname "$SRC_DIR")"
    git clone "$REPO_URL" "$SRC_DIR"
fi

exec "$SRC_DIR/install.sh" -y "$@"
