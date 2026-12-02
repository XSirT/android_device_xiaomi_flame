#
# Flarix OS for Xiaomi flame
# Built on AOSP (like every OEM ROM); everything user-facing comes from vendor/flarix.
#
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/vabc_features.mk)

# Device
$(call inherit-product, device/xiaomi/flame/device.mk)

# Google Play Store only. Default on; build without it: FLARIX_GAPPS=false m
FLARIX_GAPPS ?= true
ifeq ($(FLARIX_GAPPS),true)
$(call inherit-product, device/xiaomi/flame/gapps.mk)
endif

# Flarix OS: branding, Flarix Setup, Flarix Launcher, fonts, boot animation, Glass, Pill, Studio
$(call inherit-product, vendor/flarix/config/flarix.mk)

PRODUCT_NAME := flarix_flame
PRODUCT_DEVICE := flame
PRODUCT_MANUFACTURER := Xiaomi
PRODUCT_BRAND := POCO
PRODUCT_MODEL := POCO M7 5G

PRODUCT_SYSTEM_NAME := flame
PRODUCT_SYSTEM_DEVICE := flame
