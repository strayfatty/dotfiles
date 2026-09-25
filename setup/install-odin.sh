#!/usr/bin/env sh
set -euo pipefail

INSTALL_ROOT="/opt/odin"
ODIN_LINK="/usr/local/bin/odin"

for command in curl tar sudo; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "Required command not found: $command" >&2
        exit 1
    fi
done

case "$(uname -m)" in
    x86_64)
        platform="linux-amd64"
        ;;
    aarch64 | arm64)
        platform="linux-arm64"
        ;;
    *)
        echo "Unsupported architecture: $(uname -m)" >&2
        exit 1
        ;;
esac

echo "Checking the latest Odin release..."

latest_release_url="$(
    curl --fail --silent --show-error \
        --location \
        --output /dev/null \
        --write-out '%{url_effective}' \
        https://github.com/odin-lang/Odin/releases/latest
)"

latest_version="${latest_release_url##*/}"
archive_name="odin-${platform}-${latest_version}.tar.gz"
download_url="https://github.com/odin-lang/Odin/releases/download/${latest_version}/${archive_name}"
installation_directory="$INSTALL_ROOT/$latest_version"

if command -v odin >/dev/null 2>&1; then
    installed_version="$(odin version 2>/dev/null || true)"

    if [[ "$installed_version" == *"$latest_version"* ]]; then
        echo "$latest_version is already installed:"
        echo "$installed_version"
        exit 0
    fi

    echo "Currently installed: ${installed_version:-unknown}"
else
    echo "Odin is not currently available through PATH."
fi

echo "Latest release: $latest_version"
echo "Destination:    $installation_directory"
echo

read -r -p "Install $latest_version? [y/N] " confirmation

case "$confirmation" in
    y | Y | yes | YES) ;;
    *)
        echo "Installation cancelled."
        exit 0
        ;;
esac

if [[ -e "$installation_directory" ]]; then
    echo "$installation_directory already exists." >&2
    exit 1
fi

temporary_directory="$(mktemp -d)"
trap 'rm -rf -- "$temporary_directory"' EXIT

archive_path="$temporary_directory/$archive_name"
extraction_directory="$temporary_directory/extracted"

echo "Downloading $download_url..."

curl --fail --location --show-error \
    --output "$archive_path" \
    "$download_url"

mkdir -p "$extraction_directory"

tar -xzf "$archive_path" \
    -C "$extraction_directory" \
    --strip-components=1

if [[ ! -x "$extraction_directory/odin" ]]; then
    echo "The archive does not contain an Odin executable." >&2
    exit 1
fi

sudo install -d "$INSTALL_ROOT"
sudo mv "$extraction_directory" "$installation_directory"
sudo ln -sfn "$installation_directory/odin" "$ODIN_LINK"

hash -r

echo
echo "Installed successfully:"
odin version

