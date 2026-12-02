#
# Flarix OS device configuration for Xiaomi flame
#
LOCAL_PATH := device/xiaomi/flame

# Shipping / board API levels (from stock vendor build.prop)
PRODUCT_SHIPPING_API_LEVEL := 34   # ro.product.first_api_level=34
BOARD_SHIPPING_API_LEVEL := 31
BOARD_API_LEVEL := 31

# Kernel: the prebuilt Flarix GKI kernel goes into boot.img
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/prebuilts/kernel/Image:kernel

# Virtual A/B with compression
ENABLE_VIRTUAL_AB := true
PRODUCT_VIRTUAL_AB_COMPRESSION_METHOD := lz4

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION := false

# A/B update tools
PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier \
    checkpoint_gc \
    otapreopt_script

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=erofs \
    POSTINSTALL_OPTIONAL_system=true

# fastbootd
PRODUCT_PACKAGES += \
    fastbootd \
    android.hardware.fastboot-service.example_recovery

# Screen: 6.88" HD+ 720x1640 LCD, 120/60 Hz, 320 dpi, waterdrop notch
TARGET_SCREEN_HEIGHT := 1640
TARGET_SCREEN_WIDTH := 720

# Display: stock DisplayDeviceConfig files (brightness->nits map, HBM, ambient
# horizons) for every panel variant, read by AOSP DisplayManager from /product
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*.xml,$(LOCAL_PATH)/configs/displayconfig,$(TARGET_COPY_OUT_PRODUCT)/etc/displayconfig)

# Device overlays (refresh rate, LCD/no AOD, brightness) as runtime resource overlays
PRODUCT_PACKAGES += \
    FlarixFlameFrameworkOverlay \
    FlarixFlameSystemUIOverlay

# Calls / VoLTE / VoWiFi: Qualcomm IMS pieces from stock system_ext.
# The list is proprietary-files-ims.txt; github.com/XSirT/android_vendor_xiaomi_flame holds them
# (its "Extract blobs" workflow pulls them from the stock firmware) and is synced to vendor/xiaomi/flame.
ifneq ($(wildcard vendor/xiaomi/flame/flame-vendor.mk),)
$(call inherit-product, vendor/xiaomi/flame/flame-vendor.mk)
endif

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)

# The stock vendor is Android 15 "mivendor"; the Flarix system is Android 16.
# Treble keeps them compatible; this flag avoids a build failure on that mix.
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false
