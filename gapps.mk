#
# Flarix OS: Google Play Store only (no other Google apps).
# Source: MindTheGapps (Android 16 "baklava") synced to vendor/gapps by the local manifest.
# Play Store cannot run alone: it needs Google Play services (GmsCore) and
# Google Services Framework, plus their permission/sysconfig files. Nothing else is added:
# no Google Setup Wizard (Flarix Setup stays), no Assistant/Velvet, no Wellbeing,
# no Gboard/TalkBack/Markup, no contacts/calendar sync adapters.
#
ifneq ($(wildcard vendor/gapps/arm64/arm64-vendor.mk),)

PRODUCT_SOONG_NAMESPACES += \
    vendor/gapps/arm64 \
    vendor/gapps/common \
    vendor/gapps/overlay

# The three apps Play Store needs
PRODUCT_PACKAGES += \
    Phonesky \
    GmsCore \
    GoogleServicesFramework

# Permissions, sysconfig and init files Play services needs to start
PRODUCT_PACKAGES += \
    default-permissions-google.xml \
    default-permissions-mtg.xml \
    gapps.rc \
    gms_fsverity_cert.der \
    google-hiddenapi-package-allowlist.xml \
    google.xml \
    privapp-permissions-google-product.xml \
    privapp-permissions-google-system-ext.xml \
    privapp-permissions-mtg.xml \
    sysconfig-mtg.xml

# Overlays that point Android at Play services (location, network provider, settings)
PRODUCT_PACKAGES += \
    GmsOverlay \
    GmsSettingsOverlay \
    GmsSettingsProviderOverlay

else
$(warning Flarix: vendor/gapps missing - building without Play Store)
endif
