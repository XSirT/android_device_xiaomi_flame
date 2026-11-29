#
# Flarix OS for Xiaomi flame
# (LineageOS build system requires the lineage_ product prefix; all user-facing
#  branding comes from vendor/flarix.)
#
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/vabc_features.mk)

# Device
$(call inherit-product, device/xiaomi/flame/device.mk)

# LineageOS base
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Flarix OS layer (branding, Flarix Studio, Glass, Pill, launcher) - if present
$(call inherit-product-if-exists, vendor/flarix/config/flarix.mk)

PRODUCT_NAME := lineage_flame
PRODUCT_DEVICE := flame
PRODUCT_MANUFACTURER := Xiaomi
PRODUCT_BRAND := POCO
PRODUCT_MODEL := POCO M7 5G

PRODUCT_SYSTEM_NAME := flame
PRODUCT_SYSTEM_DEVICE := flame

# Keep the stock fingerprint so Play Integrity sees a certified build
PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="flame-user 16 BP2A.250605.031.A3 OS3.0.2.0.WGUCNXM release-keys" \
    BuildFingerprint=Xiaomi/missi/missi:16/BP2A.250605.031.A3/OS3.0.2.0.WGUCNXM:user/release-keys \
    DeviceName=flame \
    DeviceProduct=flame \
    SystemName=flame \
    SystemDevice=flame
