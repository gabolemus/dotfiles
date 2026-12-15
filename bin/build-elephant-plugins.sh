#!/usr/bin/env bash
set -Eeuo pipefail

BASE_DIR="${1:-}"
INSTALL_DIR="/usr/lib/elephant"

if [[ -z "$BASE_DIR" ]]; then
    echo "Usage: $0 <base-directory>"
    exit 1
fi

if [[ ! -d "$BASE_DIR" ]]; then
    echo "Error: base directory does not exist: $BASE_DIR"
    exit 1
fi

# Directory names relative to BASE_DIR
PLUGINS=(
    "archlinuxpkgs"
    "calc"
    "clipboard"
    "desktopapplications"
    "dictionary"
    "providerlist"
    "symbols"
    "unicode"
    "websearch"
    "windows"
)

for plugin in "${PLUGINS[@]}"; do
    plugin_dir="$BASE_DIR/$plugin"

    if [[ ! -d "$plugin_dir" ]]; then
        echo "Skipping: directory not found: $plugin_dir"
        continue
    fi

    echo "Building plugin: $plugin"

    (
        cd "$plugin_dir"

    # Clean previous plugin outputs to avoid installing stale .so files
    rm -f ./*.so

    go build \
        -ldflags="-s -w" \
        -buildvcs=false \
        -buildmode=plugin \
        -trimpath \
        -o "${plugin}.so"

    shopt -s nullglob
    so_files=( ./*.so )

    if (( ${#so_files[@]} == 0 )); then
        echo "Error: build succeeded but no .so file was produced in $plugin_dir"
        exit 1
    fi

    if (( ${#so_files[@]} > 1 )); then
        echo "Error: multiple .so files found in $plugin_dir; refusing to guess:"
        printf '  %s\n' "${so_files[@]}"
        exit 1
    fi

    echo "Installing ${so_files[0]} to $INSTALL_DIR"
    #sudo install -Dm755 "${so_files[0]}" -t "$INSTALL_DIR"
    sudo install -Dm755 "${plugin}.so" "$INSTALL_DIR/${plugin}.so"
)

echo "Done: $plugin"
done
