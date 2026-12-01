#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit some common Omni stuff.
$(call inherit-product, vendor/omni/config/common.mk)

# Inherit from flame device
$(call inherit-product, device/xiaomi/flame/device.mk)

PRODUCT_DEVICE := flame
PRODUCT_NAME := omni_flame
PRODUCT_BRAND := Redmi
PRODUCT_MODEL := flame
PRODUCT_MANUFACTURER := xiaomi

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="miodm_flame-user 15 AQ3A.250604.001 OS3.0.303.0.WGUINXM release-keys"

BUILD_FINGERPRINT := Redmi/flame/flame:15/AQ3A.250604.001/OS3.0.303.0.WGUINXM:user/release-keys
