#!/usr/bin/env sh

cat ~/.local/state/calamity/sequences.txt 2>/dev/null

exec "$@"
