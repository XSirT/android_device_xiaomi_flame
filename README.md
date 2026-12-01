# Flarix OS: Xiaomi flame device tree

POCO M7 5G / Redmi 14C 5G / Redmi 14R 5G, Snapdragon 4 Gen 2 (parrot / ravelin)

Flarix OS is its own ROM: Flarix Launcher, Flarix Setup, Flarix Glass, the Flarix Pill,
Flarix Studio and the Flarix kernel. This repo is the device tree that makes it run on flame.
It was written from scratch from the stock HyperOS 3 firmware (Android 16 system,
Android 15 vendor, Linux 6.6 GKI).

## What runs on the phone
- **Flarix OS:** system, system_ext, product, init_boot.
- **Flarix kernel:** prebuilt `Image` in `prebuilts/kernel/` (6.6 GKI + KernelSU-Next/SUSFS).
- **Kept stock:** vendor, odm, vendor_dlkm, system_dlkm, vendor_boot, dtbo, so camera,
  modem, display, audio and fingerprint use Xiaomi's own working code.
- **Dropped:** `mi_ext` (Xiaomi app overlays).

## Stock firmware dump
The decoded stock firmware (every file, props, `.dts`, kernel modules, partition images)
is published by the `Dump stock firmware` workflow:
- release `stock-<version>`: partition and firmware images
- branch `dump/<version>`: extracted files
- branches `aospdtgen/<version>` and `twrpdtgen/<version>`: auto-generated reference trees

## Before the first build: two values to fill in
Run on the phone (stock HyperOS 3 or any ROM on it):
```
adb shell lpdump | grep -iE "size|group"
adb shell blockdev --getsize64 /dev/block/by-name/init_boot_a
```
Then in `BoardConfig.mk` replace `FLARIX_SET_FROM_LPDUMP` (super size) and
`FLARIX_SET_FROM_LPDUMP_MINUS_4MB` (group size = super minus 4194304), and check
`BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE`.

## Building from source
Flarix OS is built on AOSP (Android 16), the same way OEM ROMs like ColorOS and HyperOS are.
The Flarix parts (Setup, Launcher, overlays, fonts, boot animation, branding) come from
`vendor/flarix` (repo `flarix-gsi`, see its `config/flarix.mk` and `Android.bp`).
A full source build needs a build server (about 300 GB of disk); GitHub Actions is too small.
```
repo init -u https://android.googlesource.com/platform/manifest -b android16-qpr2-release --depth=1
mkdir -p .repo/local_manifests && cp flarix_local_manifest.xml .repo/local_manifests/flarix.xml
repo sync -c -j8 --no-tags --no-clone-bundle
device/xiaomi/flame/scripts/extract-stock-images.sh <HyperOS3 fastboot .tgz>
cp <Flarix kernel Image> device/xiaomi/flame/prebuilts/kernel/Image
ls build/release/release_configs/        # pick the release name for lunch (bp2a in AndroidProducts.mk)
. build/envsetup.sh && lunch flarix_flame-bp2a-userdebug && m
```

## Known risks for the first boots (expected, fixed with logs)
- VoLTE/VoWiFi: Qualcomm's system-side IMS pieces (ims, qti-telephony) are not in AOSP; take them from the stock system_ext dump.
- HALs the Android 16 system wants that the Android 15 vendor doesn't declare (VINTF).
- Display cutout/rounded-corner overlay still to be taken from the stock overlay APK.
- `lunch` release name (`bp2a`) to be confirmed against the synced AOSP tag.
- Default home: Flarix Launcher and Launcher3 (kept for Recents) are both installed; Flarix Setup should set Flarix Launcher as home.
