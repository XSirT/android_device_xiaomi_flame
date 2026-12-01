# VINTF notes (stock OS3.0.303.0.WGUINXM vendor)

- Vendor manifests: `vendor/etc/vintf/manifest_parrot.xml`, `manifest_ravelin.xml`
  and the fragments listed in `stock_vendor_manifest_fragments.txt` (all stay in the
  prebuilt vendor image, Flarix does not touch them).
- Device compatibility matrix (`stock_vendor_compatibility_matrix.xml`) - what the
  vendor needs from the system:
  - `android.frameworks.sensorservice` (optional, AOSP provides it)
  - `vendor.qti.hardware.sigma_miracast_aidl` (optional, Qualcomm system_ext)
  - `vendor.qti.qccsyshal_aidl` / `IQccsyshal/default` (optional, Qualcomm system_ext)
  - `system-sdk 35` - an Android 16 system lists 28..36, so this passes.
- Nothing is mandatory, so an AOSP Android 16 system passes the vendor check.
- Calls/VoLTE need the Qualcomm IMS side on system_ext: `../../proprietary-files-ims.txt`.
