#!/usr/bin/env bash
# Pull the stock vendor-side images that Flarix OS ships unchanged.
# Usage: scripts/extract-stock-images.sh <HyperOS 3 fastboot ROM .tgz for flame>
# Example ROM: flame_..._OS3.0.x.0.WGUINXM_..._images_..._16.0.tgz (India)
#              or the WGUCNXM China one. Use the SAME region the phone runs.
set -euo pipefail
ROM_TGZ="${1:?give the fastboot ROM .tgz}"
HERE="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$HERE/prebuilts/images"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$OUT"

need() { command -v "$1" >/dev/null || { echo "missing tool: $1"; exit 1; }; }
need tar; need lpunpack; need simg2img

echo "[1/3] Unpacking fastboot ROM..."
tar -xzf "$ROM_TGZ" -C "$WORK" --wildcards '*/images/*'
IMG="$(dirname "$(find "$WORK" -name vendor_boot.img | head -1)")"
[ -d "$IMG" ] || { echo "images folder not found in $ROM_TGZ"; exit 1; }

echo "[2/3] Copying non-dynamic images..."
for p in vendor_boot dtbo; do cp "$IMG/$p.img" "$OUT/$p.img"; done

echo "[3/3] Extracting vendor-side partitions from super..."
SUPER="$WORK/super.raw"
if ls "$IMG"/super.img.* >/dev/null 2>&1; then
  simg2img $(ls "$IMG"/super.img.* | sort -V) "$SUPER"
else
  simg2img "$IMG/super.img" "$SUPER" 2>/dev/null || cp "$IMG/super.img" "$SUPER"
fi
mkdir -p "$WORK/lp"
lpunpack "$SUPER" "$WORK/lp"
for p in vendor odm vendor_dlkm system_dlkm; do
  src="$WORK/lp/${p}_a.img"; [ -f "$src" ] || src="$WORK/lp/$p.img"
  [ -f "$src" ] || { echo "missing $p in super"; exit 1; }
  cp "$src" "$OUT/$p.img"
done

echo "Done. Images in $OUT:"
ls -l "$OUT"
echo "Note: mi_ext is intentionally NOT shipped, so Xiaomi's app overlays"
echo "(listed as nofail in the stock fstab) are skipped on Flarix OS."
