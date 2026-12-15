# KernelX OS architecture

KernelX OS 1.0.0 is configured as a Debian 13 Trixie ARM64 live system built with Debian Live Build. The target is systemd, UEFI GRUB (`grub-efi`), X11, Xfce 4.20, and LightDM. The root filesystem is SquashFS with XZ compression and the installed mksquashfs default settings; no generic compression-level option is passed because mksquashfs 4.6.1 does not support that option for XZ. `auto/config` is the single reproducible live-build configuration entry point; running it configures build inputs and does not generate an image.

`config/package-lists/` separates essential live packages, desktop packages, optional developer references, and build-host dependencies. `config/includes.chroot/` contains target filesystem defaults (including the lightweight developer manager and user skeleton). `config/hooks/live/` contains deterministic build-time integration. `config/bootloaders/grub-pc/` supplies custom GRUB theme/splash inputs; Debian live-build uses the same GRUB configuration path for GRUB EFI.

The default live user is `kernelx`; `live-config` creates it at boot and seeds it from `/etc/skel`. Boot parameters enable persistence support, but users must provide a writable persistence medium configured with `persistence.conf`. Debian Installer is disabled pending a validated compatible installer flow. There is no installer claim in this release configuration.

Build host and generated artifacts are kept separate. `build/build-iso.sh` is gated behind `--generate`, checks preconditions, refuses overwrites, and logs an approved build. The pre-build validator only configures a temporary copy and runs package simulations; it never invokes `lb build`.
