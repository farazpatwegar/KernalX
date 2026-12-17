# Release checklist — KernelX OS 1.0.0

This checklist distinguishes configuration review from runtime acceptance. A checked configuration item does not mean the feature has been tested from a booted ISO.

## Configuration ready

- [x] Debian 13 Trixie / ARM64 metadata and package candidates checked.
- [x] Host-only build dependencies separated from target lists.
- [x] Optional developer environments absent from base ISO lists.
- [x] Xfce, LightDM, NetworkManager, PipeWire, user defaults, and KernelX styling configured.
- [x] Original KernelX logo and wallpaper added; GRUB/Plymouth/OS release branding configured.
- [x] ARM64 UEFI GRUB, live account, persistence readiness, and SquashFS configured.
- [x] Debian Installer live mode enabled; installation can prompt for an individual user account.
- [x] Firefox ESR included as the default browser; heavyweight editor omitted and no third-party APT source is staged.
- [x] Live and fail-safe boot entries use the same `kernelx` account; greeter and installer GRUB entries use KernelX branding.
- [x] Pre-build validator, guarded builder, checksum script, docs, TODO and status updated.

## Required before release

- [x] ISO generation authorized by the project owner; preserve the prior release until the replacement verifies.
- [x] Provide at least 4 GiB of Linux-visible `MemTotal` and 20 GiB free build disk. Current host resource check is recorded in the latest `BUILD_STATUS.md` entry.
- [ ] Run the gated build command and preserve the build log.
- [ ] Confirm output is `output/KernelX-OS-1.0.0-arm64.iso`; calculate SHA-256 and verify it.
- [ ] Inspect the ISO system area/El Torito UEFI entries and package contents.
- [ ] Boot in UTM on Apple Silicon and verify live-user desktop, LightDM, Firefox ESR, network, audio, file manager, power manager, the dock, status bar, command palette, KernelX Hub, branding, and no autologin on the installed system.
- [ ] Test persistence on disposable virtual media; do not test using valuable disks.
- [ ] Measure ISO size, boot time, idle RAM/CPU/services, and report measured vs expected performance.
- [ ] Boot the installer on ARM64 UTM/hardware; verify account creation, disk selection, installed system boot, and KernelX branding.
- [ ] Update release notes/status with actual boot and performance evidence before calling it released.

Until every required runtime item above is complete, describe the image as a release candidate and do not publish it as a stable release.
