# KernelX OS 1.0.0 — release preparation notes

KernelX OS 1.0.0 is prepared as a Debian 13 Trixie ARM64 live desktop. The desktop uses Xfce 4.20 on X11 with LightDM, Nord Dark colors, Papirus icons, JetBrains Mono, and Plank. Firefox ESR is the default browser. Visual Studio Code and language environments are not preinstalled; optional terminal editors and language environments are available through Debian packages and `kernelx-dev`.

The live-build configuration selects ARM64, UEFI GRUB, a live account, Debian Installer live mode, NetworkManager, persistence readiness, and an XZ-compressed SquashFS root filesystem. Only Debian repositories are configured for the base image. KernelX branding covers the boot menu, live desktop, login screen, system identity, installer artwork, and Plymouth. A new release image still needs a build and ARM64 boot/install acceptance tests.
