#!/usr/bin/env bash
# Download a Xiaomi fastboot ROM (.tgz) and decode everything in it:
#  - firmware images, super.img -> logical partitions -> extracted file trees
#  - boot / init_boot / vendor_boot / dtbo -> kernel, ramdisks, dtb -> dts, kernel config
#  - props, file lists, kernel module lists, proprietary file list
# Usage: dump-firmware.sh <fastboot .tgz url> <work dir>
set -uo pipefail
URL="$1"; W="$2"
HERE="$(cd "$(dirname "$0")" && pwd)"
FW="$W/fw"; PARTS="$W/parts"; D="$W/dump"; OUT="$W/out"
mkdir -p "$FW" "$PARTS" "$D" "$OUT/images"
log() { echo; echo "=== $* ($(date +%H:%M:%S), free: $(df -h "$W" | awk 'NR==2{print $4}'))"; }

log "download + unpack (streamed)"
curl -fL --retry 5 --retry-delay 10 "$URL" | tar -xz -C "$FW" || { echo "download failed"; exit 1; }
IMG="$(dirname "$(find "$FW" -name 'super.img*' -o -name 'boot.img' | head -1)")"
echo "images dir: $IMG"; ls -la "$IMG"
cp "$FW"/*/*.sh "$FW"/*/*.bat "$OUT/" 2>/dev/null || true

log "super.img -> logical partitions"
SUPER="$IMG/super.img"
if [ ! -f "$SUPER" ] && ls "$IMG"/super.img.* >/dev/null 2>&1; then
  simg2img $(ls "$IMG"/super.img.* | sort -V) "$W/super.raw"
elif file "$SUPER" | grep -qi sparse; then
  simg2img "$SUPER" "$W/super.raw"
else
  mv "$SUPER" "$W/super.raw"
fi
rm -f "$IMG"/super.img*
mkdir -p "$D/_info"; python3 "$W/tools/lpunpack.py" --info "$W/super.raw" > "$D/_info/super-metadata.txt" 2>&1 || true
echo "super raw size: $(stat -c %s "$W/super.raw")" | tee -a "$D/_info/super-metadata.txt"
grep -iE "size|group|Name:" "$D/_info/super-metadata.txt" | head -40
python3 "$W/tools/lpunpack.py" "$W/super.raw" "$PARTS" || { echo "lpunpack failed"; exit 1; }
rm -f "$W/super.raw"
# keep the _a slot (the _b slot is empty in factory images), drop the suffix
for f in "$PARTS"/*_b.img; do [ -s "$f" ] || rm -f "$f"; done
for f in "$PARTS"/*_a.img; do mv "$f" "${f%_a.img}.img"; done
find "$PARTS" -size 0 -delete
ls -la "$PARTS"

log "extract logical partitions"
extract() {  # image -> dir
  local img="$1" dir="$2"; mkdir -p "$dir"
  if fsck.erofs --extract="$dir" --overwrite --preserve "$img" >/dev/null 2>&1; then echo "erofs: $(basename "$img")"
  elif debugfs -R "rdump / $dir" "$img" >/dev/null 2>&1; then echo "ext4: $(basename "$img")"
  else echo "!! could not extract $(basename "$img") ($(file -b "$img" | cut -c1-60))"; fi
}
for p in "$PARTS"/*.img; do n="$(basename "$p" .img)"; extract "$p" "$D/$n"; done
# vendor_dlkm / odm / system_dlkm can also be plain images next to super
for n in vendor_dlkm system_dlkm odm_dlkm; do
  [ -d "$D/$n" ] || { [ -f "$IMG/$n.img" ] && extract "$IMG/$n.img" "$D/$n"; }
done

log "boot images"
for n in boot init_boot vendor_boot recovery dtbo vendor_kernel_boot; do
  [ -f "$IMG/$n.img" ] || continue
  cp "$IMG/$n.img" "$D/$n.img"
  [ "$n" = dtbo ] && continue
  mkdir -p "$D/bootimg/$n"
  python3 "$W/tools/mkbootimg/unpack_bootimg.py" --boot_img "$IMG/$n.img" --out "$D/bootimg/$n" --format=mkbootimg \
    > "$D/bootimg/$n/mkbootimg_args.txt" 2>&1 || echo "!! unpack $n failed"
  python3 "$W/tools/mkbootimg/unpack_bootimg.py" --boot_img "$IMG/$n.img" --out "$D/bootimg/$n" \
    > "$D/bootimg/$n/header.txt" 2>&1 || true
  for rd in "$D/bootimg/$n"/ramdisk "$D/bootimg/$n"/vendor_ramdisk*; do
    [ -f "$rd" ] || continue
    x="$rd.d"; mkdir -p "$x"
    (cd "$x" && { lz4 -dc "$rd" 2>/dev/null || gzip -dc "$rd" 2>/dev/null || cat "$rd"; } | cpio -idm --quiet 2>/dev/null) || true
    echo "ramdisk $(basename "$rd"): $(find "$x" -type f | wc -l) files"
  done
done
python3 "$HERE/bootparts.py" "$D" || true

log "props, file lists, modules"
mkdir -p "$D/_info/props" "$D/_info/filelists"
find "$D" -name '*.prop' -not -path '*/_info/*' | while read -r f; do
  rel="${f#$D/}"; mkdir -p "$D/_info/props/$(dirname "$rel")"; cp "$f" "$D/_info/props/$rel"
done
for d in "$D"/*/; do
  n="$(basename "$d")"; [ "$n" = _info ] && continue
  (cd "$d" && find . -type f | sed 's|^\./||' | sort) > "$D/_info/filelists/$n.txt"
done
find "$D" -name '*.ko' | sed "s|^$D/||" | sort > "$D/_info/kernel-modules.txt"
find "$D" -name 'modules.load*' -o -name 'modules.dep' | sed "s|^$D/||" > "$D/_info/modules-load-files.txt"
# proprietary-files style list: everything shipped in vendor / odm / vendor_dlkm
for n in vendor odm vendor_dlkm; do
  [ -d "$D/$n" ] && (cd "$D/$n" && find . -type f | sed "s|^\./|$n/|" | sort)
done > "$D/_info/proprietary-files.txt"

log "firmware images for the release"
for f in "$IMG"/*.img "$IMG"/*.bin "$IMG"/*.elf "$IMG"/*.mbn; do
  [ -f "$f" ] || continue
  case "$(basename "$f")" in super*) continue;; esac
  cp "$f" "$OUT/images/"
done
for p in "$PARTS"/*.img; do zstd -T0 -6 -q "$p" -o "$OUT/images/$(basename "$p").zst"; done
rm -rf "$PARTS"
(cd "$OUT/images" && for f in *; do
  s=$(stat -c %s "$f"); if [ "$s" -gt 1990000000 ]; then split -b 1900M -d "$f" "$f.part"; rm "$f"; fi
done)
(cd "$OUT/images" && sha256sum * > SHA256SUMS)
du -sh "$D" "$OUT/images"
log "done"
