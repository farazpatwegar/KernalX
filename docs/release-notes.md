# KernelX OS 1.0.0 — release candidate

KernelX OS 1.0.0 is prepared as a Debian 13 Trixie ARM64 live desktop. The desktop uses Xfce 4.20 on X11 with LightDM, Nord Dark colors, Papirus icons, JetBrains Mono, and a Docklike taskbar with Whisker menu. Firefox ESR is the default browser. Visual Studio Code and language environments are not preinstalled; optional terminal editors and language environments are available through Debian packages and `kernelx-dev`.

The live-build configuration selects ARM64, UEFI GRUB, a live account, Debian Installer live mode, NetworkManager, persistence readiness, and an XZ-compressed SquashFS root filesystem. Only Debian repositories are configured for the base image. KernelX branding covers the boot menu, live desktop, login screen, system identity, installer artwork, and Plymouth.

## Verification status

This is a release candidate, not a completed stable release. A fresh ISO build, checksum/EFI metadata checks, ARM64 boot tests, installer-to-disk test, and installed-system first boot are required before publishing as a release. Desktop behavior, persistence, and performance must also be tested and recorded. See [the build and release guide](build-instructions.md), [release checklist](release-checklist.md), and [current build status](../BUILD_STATUS.md).

Do not treat configuration or static validation as proof that the ISO boots or installs successfully. Do not install a candidate on a disk containing valuable data.
