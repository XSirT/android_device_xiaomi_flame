#
# Flarix OS device tree for Xiaomi flame
# POCO M7 5G / Redmi 14C 5G / Redmi 14R 5G (Snapdragon 4 Gen 2, "parrot"/"ravelin")
#
# Strategy (v1): build system, system_ext and product from source (Flarix OS on
# LineageOS 23 / Android 16) and ship the stock HyperOS 3 vendor-side images as
# prebuilts. This keeps camera, modem, display and audio exactly as Xiaomi ships
# them. Values below come from the stock OS3.0.2.0.WGUCNXM firmware.
#
DEVICE_PATH := device/xiaomi/flame

# Architecture: 2x Cortex-A78 + 6x Cortex-A55
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a-dotprod
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a78

# Platform
TARGET_BOARD_PLATFORM := parrot
TARGET_BOOTLOADER_BOARD_NAME := flame
TARGET_NO_BOOTLOADER := true
BOARD_VENDOR := xiaomi

# A/B with Virtual A/B compression (stock: ro.virtual_ab.compression.enabled=true)
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    boot init_boot dtbo vendor_boot \
    system system_ext product \
    system_dlkm vendor vendor_dlkm odm \
    vbmeta vbmeta_system

# Boot image: header v4, GKI kernel in boot, generic ramdisk in init_boot
BOARD_BOOT_HEADER_VERSION := 4
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_CMDLINE := video=vfb:640x400,bpp=32,memsize=3072000 nokaslr log_buf_len=2M bootconfig
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_RAMDISK_USE_LZ4 := true

# Kernel: prebuilt Flarix kernel (GKI android15-6.6) - see prebuilts/kernel/README.md
TARGET_FORCE_PREBUILT_KERNEL := true
BOARD_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilts/kernel/Image
TARGET_PREBUILT_KERNEL := $(BOARD_PREBUILT_KERNEL)

# Partition sizes (bytes). boot and vendor_boot measured from stock images.
BOARD_BOOTIMAGE_PARTITION_SIZE := 100663296
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 100663296
BOARD_DTBOIMG_PARTITION_SIZE := 24117248
# init_boot is not in the firmware dump. 8 MiB is the usual value; CONFIRM with:
#   adb shell blockdev --getsize64 /dev/block/by-name/init_boot_a
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 8388608

# Dynamic partitions. Super size is NOT in the dump; CONFIRM with:
#   adb shell lpdump | grep -iE "size|group"
# and replace both values below before the first build.
BOARD_SUPER_PARTITION_SIZE := FLARIX_SET_FROM_LPDUMP
BOARD_SUPER_PARTITION_GROUPS := xiaomi_dynamic_partitions
BOARD_XIAOMI_DYNAMIC_PARTITIONS_SIZE := FLARIX_SET_FROM_LPDUMP_MINUS_4MB
BOARD_XIAOMI_DYNAMIC_PARTITIONS_PARTITION_LIST := \
    system system_ext product system_dlkm vendor vendor_dlkm odm

# Filesystems: stock uses erofs (fstab also accepts ext4)
BOARD_EXT4_SHARE_DUP_BLOCKS := true
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_ODM := odm
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm
TARGET_COPY_OUT_SYSTEM_DLKM := system_dlkm
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs

# Stock vendor-side images (filled by scripts/extract-stock-images.sh)
BOARD_PREBUILT_VENDORIMAGE := $(DEVICE_PATH)/prebuilts/images/vendor.img
BOARD_PREBUILT_ODMIMAGE := $(DEVICE_PATH)/prebuilts/images/odm.img
BOARD_PREBUILT_VENDOR_DLKMIMAGE := $(DEVICE_PATH)/prebuilts/images/vendor_dlkm.img
BOARD_PREBUILT_SYSTEM_DLKMIMAGE := $(DEVICE_PATH)/prebuilts/images/system_dlkm.img
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilts/images/dtbo.img
BOARD_PREBUILT_VENDOR_BOOTIMAGE := $(DEVICE_PATH)/prebuilts/images/vendor_boot.img

# Recovery: stock recovery ramdisk lives in the prebuilt vendor_boot;
# OrangeFox can still be flashed over it as before.
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888

# Verified boot: stock uses vbmeta + vbmeta_system chained
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
BOARD_AVB_VBMETA_SYSTEM := system system_ext product
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA4096
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 1

# Properties
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/configs/props/system.prop
TARGET_PRODUCT_PROP += $(DEVICE_PATH)/configs/props/product.prop

# VINTF: the stock vendor image carries its own manifest and matrix.
# Any HAL the Flarix system needs that stock doesn't declare goes in
# a framework compatibility matrix here after the first boot logs.

# SEPolicy: vendor sepolicy comes from the prebuilt vendor image
BOARD_SEPOLICY_IGNORE_VENDOR_CHECKS := true

# Security patch level must not go below stock (stock OS3.0.2.0 vendor: 2025-12-01)
VENDOR_SECURITY_PATCH := 2025-12-01
BOOT_SECURITY_PATCH := $(VENDOR_SECURITY_PATCH)
