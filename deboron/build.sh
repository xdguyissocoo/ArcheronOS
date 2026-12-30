# Deboron build (on an Arch host with archiso; packages pulled from Debian-compatible sources)
# Usage: sudo ./build.sh
set -euo pipefail
PROFILE_DIR="$(cd "$(dirname "$0")" && pwd)"
OUT_DIR="$(cd "$(dirname "$0")" && pwd)/out"
if [[ $EUID -ne 0 ]]; then echo "Run as root" >&2; exit 1; fi
mkdir -p "$OUT_DIR" /var/tmp/deboron-build
mkarchiso -v -w /var/tmp/deboron-build/work -o "$OUT_DIR" "$PROFILE_DIR"
sha256sum "$OUT_DIR"/*.iso > "$OUT_DIR/deboron-*.iso.sha256" 2>/dev/null || true
ls -lh "$OUT_DIR"/*.iso
