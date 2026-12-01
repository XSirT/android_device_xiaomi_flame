PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/flarix_flame.mk

# Release config: bp2a = Android 16 (confirm with `ls build/release/aconfig` on the synced tag)
COMMON_LUNCH_CHOICES := \
    flarix_flame-bp2a-user \
    flarix_flame-bp2a-userdebug \
    flarix_flame-bp2a-eng
