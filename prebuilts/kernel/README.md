# Flarix kernel

Put the Flarix kernel `Image` here (built by the flarix-kernel repo's GitHub
workflow, or `build-flarix-kernel.sh`).

- Base: Google GKI `android15-6.6-2025-04_r13` (same commit as stock HyperOS 3, 6.6.82)
- Adds: KernelSU-Next + SUSFS, BBR default, Flarix branding
- Vendor modules stay stock (vendor_boot / vendor_dlkm), KMI unchanged
