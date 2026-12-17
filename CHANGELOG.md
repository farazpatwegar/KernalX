# Changelog

## Unreleased

- New Graphite & Volt identity: GTK and window themes, logo, boot artwork, wallpapers, terminal colours and shell prompt.
- New layout: left dock and bottom status bar. New command palette, KernelX Hub (replaces the Developer Manager window and the Setup menu entry) and `kx` command.
- Fixed: installed systems kept the live account autologin; Debian base-files upgrades could overwrite the KernelX `os-release`; a bare Super shortcut conflicted with Super+letter shortcuts.
- Added SPICE/QEMU guest tools, archive handling and XDG utilities.

## Unreleased

- Fixed common install failures: missing or cdrom-only APT sources, over-estimated disk needs, apt locks, stale lists and users without sudo. Added `kernelx-dev repair`.
- Added PostgreSQL, MariaDB, Redis and SQLite; Laravel PHP extensions; category tabs.
- Security: firewall on by default, automatic security updates, AppArmor, kernel hardening, screen locker, `kernelx-security`.
- Developer base: git, curl, SSH client, completion and a git-aware prompt.
- Added a graphical Developer Manager with search, status, install/remove and its own icons.
- Fixed installs failing on fresh images with no APT package lists.
- Fixed the terminal menu continuing after failed checks; it now lists all 16 environments and can remove them.
- Fixed Node.js and React Native blocking each other's removal.
- Added post-install steps (Docker service and group, pipx PATH), keyboard shortcuts and a Nord terminal theme.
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
