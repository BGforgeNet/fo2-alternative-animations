#!/bin/bash

set -xeu -o pipefail

EXTRA_DIR="$(realpath extra)"
BIN_DIR="$EXTRA_DIR/bin"
SETS_DIR="$(realpath sets)"

DAT3_VERSION="v0.11.5"
DAT3_URL="https://github.com/BGforgeNet/dat3/releases/download/${DAT3_VERSION}/dat3"
# Versioned names, so a version bump never runs a stale download.
DAT3="$BIN_DIR/dat3-$DAT3_VERSION"
# zlib level for every .dat: 6 packs in under half the time of 9, for archives about 1% larger.
DAT3_LEVEL=6

# Download once, through a temporary name, so an interrupted download is never taken for a complete one.
function fetch() {
    local url="$1"
    local path="$2"
    if [[ ! -f "$path" ]]; then
        mkdir -p "$(dirname "$path")"
        wget -nv -O "$path.part" "$url"
        mv "$path.part" "$path"
    fi
}

fetch "$DAT3_URL" "$DAT3"
chmod +x "$DAT3"

# Release asset names are the set names; other mods fetch them by name.
for set_dir in "$SETS_DIR"/*/; do
    set_name="$(basename "$set_dir")"
    "$DAT3" a -c "$DAT3_LEVEL" -C "$set_dir" "$SETS_DIR/$set_name.dat" '*'
done
