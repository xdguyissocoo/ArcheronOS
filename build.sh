#!/usr/bin/env bash
# build.sh - Build the Archeron x86_64 live ISO
# Usage: sudo ./build.sh
set -euo pipefail

PROFILE_DIR="$(cd "$(dirname "$0")/archiso" && pwd)"
OUT_DIR="$(cd "$(dirname "$0")" && pwd)/out"
WORK_DIR="/var/tmp/archeron-build"

if [[ $EUID -ne 0 ]]; then
    echo "ERROR: mkarchiso requires root. Run with sudo." >&2
    exit 1
fi

for cmd in mkarchiso pacman; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ERROR: '$cmd' not found. Install archiso (and archlinux-keyring) on an Arch host." >&2
        exit 1
    fi
done

mkdir -p "$OUT_DIR" "$WORK_DIR"
rm -rf "$WORK_DIR"/*

echo "==> Building local Calamares repo (if not present)..."
if [[ -d "$(dirname "$0")/calamares/repo" ]]; then
    cp -a "$(dirname "$0")/calamares/repo" "$WORK_DIR/calamares-repo"
fi

echo "==> Running mkarchiso..."
mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$PROFILE_DIR"

echo "==> ISO built:"
ls -lh "$OUT_DIR"/*.iso
echo "==> SHA256:"
sha256sum "$OUT_DIR"/*.iso
