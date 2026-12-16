# Release checklist — KernelX OS 1.0.0

## Configuration ready

- [x] Debian 13 Trixie / ARM64 metadata and package candidates checked.
- [x] Host-only build dependencies separated from target lists.
- [x] Optional developer environments absent from base ISO lists.
- [x] Xfce, LightDM, NetworkManager, PipeWire, user defaults, and Nord styling configured.
- [x] Original KernelX logo and wallpaper added; GRUB/Plymouth/OS release branding configured.
- [x] ARM64 UEFI GRUB, live account, persistence readiness, and SquashFS configured.
- [x] Debian Installer live mode enabled; installation can prompt for an individual user account.
- [x] Firefox ESR and official ARM64 Visual Studio Code included; Microsoft signing key and update source staged before package installation.
- [x] Live and fail-safe boot entries use the same `kernelx` account; greeter and installer GRUB entries use KernelX branding.
- [x] Pre-build validator, guarded builder, checksum script, docs, TODO and status updated.

## Required before release

- [x] ISO generation authorized by the project owner; preserve the prior release until the replacement verifies.
- [x] Provide at least 4 GiB of Linux-visible `MemTotal` and 20 GiB free build disk. Current host resource check is recorded in the latest `BUILD_STATUS.md` entry.
- [ ] Run the gated build command and preserve the build log.
- [ ] Confirm output is `output/KernelX-OS-1.0.0-arm64.iso`; calculate SHA-256 and verify it.
- [ ] Inspect the ISO system area/El Torito UEFI entries and package contents.
- [ ] Boot in UTM on Apple Silicon and verify live-user desktop, LightDM, network, audio, file manager, power manager, Plank, branding, and optional manager.
- [ ] Test persistence on disposable virtual media; do not test using valuable disks.
- [ ] Measure ISO size, boot time, idle RAM/CPU/services, and report measured vs expected performance.
- [ ] Boot the installer on ARM64 UTM/hardware; verify account creation, disk selection, installed system boot, and KernelX branding.
- [ ] Update release notes/status with actual boot and performance evidence before calling it released.
