# Release checklist — KernelX OS 1.0.0

## Configuration ready

- [x] Debian 13 Trixie / ARM64 metadata and package candidates checked.
- [x] Host-only build dependencies separated from target lists.
- [x] Optional developer environments absent from base ISO lists.
- [x] Xfce, LightDM, NetworkManager, PipeWire, user defaults, and Nord styling configured.
- [x] Original KernelX logo and wallpaper added; GRUB/Plymouth/OS release branding configured.
- [x] ARM64 UEFI GRUB, live account, persistence readiness, and SquashFS configured.
- [x] Pre-build validator, guarded builder, checksum script, docs, TODO and status updated.

## Required before release

- [ ] Obtain explicit approval to generate the ISO.
- [ ] Provide at least 4 GiB of Linux-visible `MemTotal` and at least 20 GiB free build disk; validate network and dependencies again. Current guest exposes 3.82 GiB. If UTM currently allocates 4096 MiB, try 4352 MiB and verify `MemTotal` after restart; do so only if the 8 GB Mac has adequate memory headroom. Do not default to 6 GiB.
- [ ] Run the gated build command and preserve the build log.
- [ ] Confirm output is `output/KernelX-OS-1.0.0-arm64.iso`; calculate SHA-256 and verify it.
- [ ] Inspect the ISO system area/El Torito UEFI entries and package contents.
- [ ] Boot in UTM on Apple Silicon and verify live-user desktop, LightDM, network, audio, file manager, power manager, Plank, branding, and optional manager.
- [ ] Test persistence on disposable virtual media; do not test using valuable disks.
- [ ] Measure ISO size, boot time, idle RAM/CPU/services, and report measured vs expected performance.
- [ ] Decide whether to add a compatible installer only after technical validation.
- [ ] Update release notes/status with actual boot and performance evidence before calling it released.
