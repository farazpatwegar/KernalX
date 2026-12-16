# Changelog

## Unreleased

- Replaced the top panel and Plank with one bottom taskbar (Whisker menu and Docklike).
- Added six original wallpapers, KernelX app icons, `kernelx-wallpaper`, `kernelx-display` and `kernelx-setup`.
- Fixed the GTK theme having no base widget styles.
- Fixed the wallpaper config targeting `monitor0` instead of the real output name.
- Added the missing SVG icon loader (`librsvg2-common`).
- Fixed build-host tools (compiler, live-build and others) being installed into the ISO.
- Added `build.sh` and `scripts/write-usb.sh`.

## 1.0.0 — pre-build configuration

- Completed Debian 13 ARM64 build-host dependency setup and verification.
- Added the optional `kernelx-dev` manager with independent profiles; no developer SDKs are in the base image list.
- Curated the Xfce 4.20 desktop package selection and `/etc/skel` defaults for Nord styling, Panel, wallpaper, and Plank.
- Added KernelX logo, wallpaper, login, GRUB/Plymouth, and OS release branding assets/configuration.
- Added reproducible ARM64 UEFI GRUB, live-user, networking, persistence-ready, and SquashFS live-build configuration.
- Added a non-generating pre-build validator, guarded build entry point, checksum preparation, release docs, and performance notes.
- Fixed GRUB theme backgrounds by reproducibly staging the existing KernelX wallpaper as the referenced PNG splash; validation now checks both theme paths and staged asset parity.
- Added timestamped log path overrides for non-generating validation and Developer Manager tests; verified the full pre-build validator on the actual project filesystem.
- Corrected build preparation notes to distinguish the 4 GiB Linux-visible RAM threshold from the larger UTM allocation required to satisfy it.
- ISO generation, first-boot validation, UTM boot testing, installer integration, and measured target performance remain pending.
