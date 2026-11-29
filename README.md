# Flarix OS device tree: Xiaomi flame

POCO M7 5G / Redmi 14C 5G / Redmi 14R 5G, Snapdragon 4 Gen 2 (parrot / ravelin)

Written from scratch from the stock HyperOS 3 firmware (OS3.0.2.0.WGUCNXM,
Android 16 system, Android 15 "mivendor", Linux 6.6.82 GKI).

## How it works (v1)
- **Built from source:** system, system_ext, product (Flarix OS on LineageOS 23), init_boot.
- **Flarix kernel:** prebuilt `Image` in `prebuilts/kernel/` (6.6.82 GKI + KernelSU-Next/SUSFS).
- **Kept stock:** vendor, odm, vendor_dlkm, system_dlkm, vendor_boot, dtbo, so camera,
  modem, display, audio and fingerprint use Xiaomi's own working code.
- **Dropped:** `mi_ext` (Xiaomi app overlays, `nofail` in stock fstab).

## Before the first build: two values to fill in
Run on the phone (stock HyperOS 3 or any ROM on it):
```
adb shell lpdump | grep -iE "size|group"
adb shell blockdev --getsize64 /dev/block/by-name/init_boot_a
```
Then in `BoardConfig.mk` replace `FLARIX_SET_FROM_LPDUMP` (super size) and
`FLARIX_SET_FROM_LPDUMP_MINUS_4MB` (group size = super minus 4194304), and check
`BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE`.

## Build on Crave (no PC needed)
```
repo init -u https://github.com/LineageOS/android.git -b lineage-23.0 --git-lfs --depth=1
mkdir -p .repo/local_manifests && cp flarix_local_manifest.xml .repo/local_manifests/flarix.xml
/opt/crave/resync.sh
device/xiaomi/flame/scripts/extract-stock-images.sh <HyperOS3 fastboot .tgz>
cp <Flarix kernel Image> device/xiaomi/flame/prebuilts/kernel/Image
. build/envsetup.sh && lunch lineage_flame-bp2a-userdebug && m bacon
```

## Known risks for the first boots (expected, fixed with logs)
- VoLTE/VoWiFi: Qualcomm's system-side IMS pieces are not in LineageOS by default.
- HALs the Android 16 system wants that the Android 15 vendor doesn't declare (VINTF).
- Display cutout/rounded-corner overlay still to be taken from the stock overlay APK.
- `lunch` release name (`bp2a`) to be confirmed against lineage-23.0.
