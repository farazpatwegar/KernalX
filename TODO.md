# KernelX OS project plan

## Verified phase status (2026-12-15 final pre-build review)

- [x] Phase 1: `logs/system-audit.log` records the original audit; current checks confirm Debian 13 Trixie ARM64, 4 CPU threads, 3.8 GiB RAM, and 52 GiB free. Host-level DNS works; the earlier failure came from sandbox network isolation. Current network evidence: `logs/network-diagnostics-20261215-1616.log`.
- [x] Phase 2: Required project inputs are present; current shell, package-list, XML/SVG, and isolated live-build configuration checks pass. Git has no commits and project files are untracked.
- [x] Phase 3: `logs/phase3-install.log` records dependency installation; current `dpkg` checks confirm all 13 build-host dependencies remain installed. `dhcpcd`-provided host DNS and Debian HTTPS both work; no configuration repair was needed.
- [x] Phase 4: Current acceptance rerun passed all 16 optional profile simulations and safety checks; package database remained unchanged. Log: `logs/phase4-dev-manager-test-20261215-1540.log`. No optional language environments were installed.
- [x] Phase 5: Curated Xfce 4.20/X11, LightDM, user defaults, dock, file manager, network, audio, and power configuration staged. Runtime boot verification awaits an ISO.
- [x] Phase 6: KernelX logo/wallpaper, Nord styling, LightDM, desktop, OS release, and Plymouth branding inputs staged. Fixed the missing GRUB `splash.png` by staging the original KernelX wallpaper reproducibly; validation checks both theme references.
- [x] Phase 7: Debian 13 ARM64 UEFI live-build configuration, live account, persistence readiness, bootloader, SquashFS, and package list configured. ISO intentionally not generated; Debian Installer disabled pending compatibility validation.
- [x] Phase 8: Final non-generating validation passed against the actual project filesystem, including 28 ARM64 candidates, clean APT simulation, shell syntax/modes, XML/SVG, GRUB references, staging parity, isolated `lb config`, host dependencies/DNS, and actual disk/RAM checks. Log: `logs/prebuild-validation-20261215-1618.log`; simulation: `logs/apt-target-simulation-20261215-1618.log`.
- [x] Phase 9: Lightweight package/service choices and performance reporting implemented. Target performance measurements remain pending an image.
- [x] Phase 10: Release, architecture, installation, build, developer, troubleshooting, testing, performance, release notes, and checklist docs updated.

## Remaining release gates

1. Adjust VM memory so Linux reports at least 4,194,304 KiB `MemTotal`; current is 4,007,372 KiB. The exact UTM slider value is not exposed in Debian. If UTM currently allocates 4096 MiB, try 4352 MiB only if the 8 GB Mac host has adequate headroom; do not default to 6 GiB. Disk has 52 GiB free and passes the 20 GiB minimum.
2. Stop for explicit approval before running `sudo ./build/build-iso.sh --generate`.
3. After approval and a successful build, verify ISO/checksum, inspect UEFI entries and package contents, boot in UTM or supported hardware, and test desktop integrations and persistence.
4. Measure ISO size and target runtime performance; decide about installer compatibility after separate validation.

The expected output is `output/KernelX-OS-1.0.0-arm64.iso`. No ISO exists and no ISO generation command has been run.
