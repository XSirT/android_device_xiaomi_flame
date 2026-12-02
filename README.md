# Flarix OS: Xiaomi flame device tree

POCO M7 5G / Redmi 14C 5G / Redmi 14R 5G, Snapdragon 4 Gen 2 (parrot / ravelin)

Flarix OS is its own ROM: Flarix Launcher, Flarix Setup, Flarix Glass, the Flarix Pill,
Flarix Studio and the Flarix kernel. This repo is the device tree that makes it run on flame.
It was written from scratch from the stock HyperOS 3 firmware (Android 16 system,
Android 15 vendor, Linux 6.6 GKI).

## What runs on the phone
- **Flarix OS:** system, system_ext, product, boot (GKI kernel + generic ramdisk; flame has no init_boot), recovery.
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

## Device facts (all read from the OS3.0.303.0.WGUINXM dump, nothing to fill in)
| What | Value | Source |
|---|---|---|
| super | 7725907968 bytes | `_info/super-metadata.txt` |
| group | `qti_dynamic_partitions`, 7715422208 bytes | same |
| boot / vendor_boot | 100663296 each, header v4 | stock images |
| recovery | 104857600, own A/B partition | stock images |
| dtbo | 24117248 (4 overlays) | stock images |
| init_boot | **none** (ramdisk is in boot) | partition list |
| panel | 720x1640 LCD, 120/60 Hz, 320 dpi, no AOD | `device_features/flame.xml`, props |
| kernel | 6.6.118-android15-8 | `_info/kernel-version.txt` |
| security patch | vendor 2026-06-05 | vendor build.prop |
| release | `bp2a` (stock id BP2A.250605.031.A3) | system build.prop |

Files taken from the dump: `configs/fstab/fstab.default`, `configs/displayconfig/`
(brightness/nits maps), `configs/vintf/` (VINTF notes), `proprietary-files-ims.txt`
(176 Qualcomm calls/VoLTE files from system_ext).

## Flashing note: delete `mi_ext`
Stock fstab overlays `mi_ext` (HyperOS apps) on top of `/product` and `/system/app`.
A full Flarix OTA rewrites super without it. If you flash images in fastbootd instead, run
`fastboot delete-logical-partition mi_ext_a` (and `_b`) first, or HyperOS apps will mix in.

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
- VoLTE/VoWiFi: the 176 files in `proprietary-files-ims.txt` must go into a `vendor/xiaomi/flame`
  blobs repo (device.mk picks up `flame-vendor.mk` once it exists). Xiaomi's own telephony jars
  are left out; if `qti-telephony-common` needs them, IMS will need a shim.
- Display cutout: HyperOS draws it from its own framework, not from an overlay, so the
  notch size is set after the first boot (`adb shell dumpsys display`).
- Default home: Flarix Launcher and Launcher3 (kept for Recents) are both installed; Flarix Setup should set Flarix Launcher as home.

## Google Play Store
Flarix ships **only the Play Store** from Google, nothing else (no Google Setup Wizard, Assistant,
Gboard, Wellbeing or sync adapters). Play Store needs Google Play services and Google Services
Framework to run, so those two come with it. Source: [MindTheGapps](https://gitlab.com/MindTheGapps/vendor_gapps)
Android 16 (`baklava`), synced to `vendor/gapps` by `flarix_local_manifest.xml`; the package list is in `gapps.mk`.

- Default build includes it. For a build without Google: `FLARIX_GAPPS=false m`
- A self-built ROM is not Play-certified. After first sign-in, register the device's GSF ID at
  google.com/android/uncertified (Google's official page for custom ROMs).
