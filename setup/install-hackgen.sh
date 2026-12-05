#!/usr/bin/env bash
set -euo pipefail

FONT_DIR="$HOME/.local/share/fonts/HackGen"

if compgen -G "$FONT_DIR/HackGenConsoleNF-*.ttf" > /dev/null; then
    echo "HackGen Console NF is already installed in $FONT_DIR"
    exit 0
fi

latest_release_url="$(
    curl --fail --silent --show-error --location \
        --output /dev/null --write-out '%{url_effective}' \
        https://github.com/yuru7/HackGen/releases/latest
)"
version="${latest_release_url##*/}"
archive="HackGen_NF_${version}.zip"

temporary_directory="$(mktemp -d)"
trap 'rm -rf -- "$temporary_directory"' EXIT

echo "Downloading $archive..."
curl --fail --location --show-error \
    --output "$temporary_directory/$archive" \
    "https://github.com/yuru7/HackGen/releases/download/${version}/${archive}"

bsdtar -xf "$temporary_directory/$archive" -C "$temporary_directory"

mkdir -p "$FONT_DIR"
cp "$temporary_directory"/*/HackGenConsoleNF-*.ttf "$FONT_DIR/"
fc-cache -f "$FONT_DIR"

echo "Installed HackGen Console NF $version"
