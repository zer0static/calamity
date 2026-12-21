#!/usr/bin/env bash

# Reads the text in a capture of a screen region. The shell picks the region with its own region
# picker and passes the capture as the first argument (see modules/areapicker/AreaPicker.qml).

image=$1
[ -f "$image" ] || exit 0

# Arch's tesseract only pulls in whichever language pack pacman offers first (Afrikaans), so
# without the English data every read comes back empty and looks like there was no text
if ! command -v tesseract >/dev/null; then
    notify-send -a calamity-shell -u critical "OCR" "tesseract is not installed"
    exit 1
fi
if ! tesseract --list-langs 2>/dev/null | grep -qx eng; then
    notify-send -a calamity-shell -u critical "OCR" "The English language data for tesseract is missing (tesseract-data-eng on Arch, tesseract-langpack-eng on Fedora)"
    exit 1
fi

text=$(tesseract "$image" stdout -l eng 2>/dev/null | tr '\n' ' ' | sed 's/  */ /g; s/^ //; s/ $//')

if [ -n "$text" ]; then
    printf '%s' "$text" | wl-copy
    notify-send -a calamity-shell "OCR" "Text copied to clipboard"
else
    notify-send -a calamity-shell -u low "OCR" "No text detected"
fi
