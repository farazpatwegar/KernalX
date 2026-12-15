# Build status

Updated: 2026-12-15 (full pre-build recheck, 16:20 +05:30)

## Current state

- Phases 1–4 have historical evidence in `logs/system-audit.log`, `logs/phase3-install.log`, and `logs/phase4-dev-manager-test.log`. Current checks confirm Debian 13 ARM64 and all 13 build-host dependencies installed.
- The earlier DNS failure was caused by sandbox network isolation: sandboxed `getent`, DNS and HTTPS calls failed, while host-level checks show the DHCP-provided resolvers and gateway are healthy. No network configuration was changed. The live resolver is managed by `dhcpcd` on `enp0s1`; NetworkManager and systemd-resolved are not installed/active. Detailed evidence: `logs/network-diagnostics-20261215-1616.log`.
- Phase 4 Developer Manager acceptance passes: all 16 profile candidate/simulation checks, interactive/help/list/status, cancellation, network/disk failures, already-installed and conflict checks, logging, repeatability, and unchanged package database. Current run: `logs/phase4-dev-manager-test-20261215-1540.log`.
- Phase 5 desktop configuration is staged for new live users through `/etc/skel`; Xfce 4.20, X11, LightDM autologin, Nord GTK styling, Papirus, JetBrains Mono, Plank startup, Thunar/GVfs, NetworkManager applet, PipeWire audio, and Xfce power/notification integration are selected.
- Phase 6 original KernelX branding is staged for desktop, login screen, OS release/system information, GRUB, and Plymouth. Continuation review found GRUB themes referenced a missing `splash.png`; `scripts/apply-branding.sh` now stages the KernelX wallpaper at that path, and validation checks both references and image parity.
- Phase 7 live-build inputs are configured by `auto/config`: Debian 13 Trixie, ARM64, UEFI GRUB, live account `kernelx`, persistence readiness, systemd, ISO image, and XZ level 3 SquashFS. Debian Installer is disabled because a compatible ARM64 installer flow is not established.
- Phase 8 passes in `logs/prebuild-validation-20261215-1618.log`: package candidates, clean target APT simulation, shell syntax/modes, XML/SVG, GRUB splash references, staged developer profiles, isolated `lb config`, all host dependencies, and resource checks. This validates build inputs, not a built ISO or UEFI boot. The APT simulation is preserved separately in `logs/apt-target-simulation-20261215-1618.log`.
- Phase 9 package/service choices are minimized and the resource/performance report separates measurements from expected effects. Target runtime performance is not measured.
- Phase 10 release documentation and checklist are complete for pre-build status.
- ISO generation has not started. `output/KernelX-OS-1.0.0-arm64.iso` does not exist.

## Verified host and validation results

- Host: Debian GNU/Linux 13.8 (Trixie), ARM64 (`arm64` / `aarch64`), kernel `6.12.121+deb13-arm64`.
- Installed dependencies: live-build, debootstrap, xorriso, squashfs-tools, grub-efi-arm64-bin, grub-common, dosfstools, mtools, rsync, build-essential, git, curl, ca-certificates. Host-level dependency and DNS checks pass when run outside the network-isolated sandbox.
- Automatic target list: 28 direct packages resolve to Debian Trixie candidates for `arm64` or `all`; a clean-state APT simulation resolves 514 new packages with zero removals. No GCC/G++, SDK, or optional developer-profile packages are in the target closure; Debian's Xfce session hard-dependency brings the `cpp` preprocessor package (and `gcc-14-base` runtime package) transitively.
- Shell syntax, executable modes, desktop XML, branding SVG, profile manifests, GRUB theme inputs, and generated live-build configuration were checked. `lb config` in an isolated temporary tree resolves `arm64`, `iso`, `grub-efi`, UEFI secure boot auto mode, and SquashFS; it does not execute `lb build`.
- Current build snapshot (16:08): 4 CPU threads, 3.8 GiB RAM (`MemTotal=4,007,372 KiB`, `MemAvailable=3,489,744 KiB`) and 52 GiB free project disk. Disk exceeds the 20 GiB minimum. The RAM guard is an exact 4 GiB Linux-visible threshold (`4,194,304 KiB`), not 4 decimal GB. Current guest memory is short by 182.6 MiB. QEMU/OVMF identifies the VM, but the UTM slider value cannot be queried from Debian. On the 8 GB Mac, do not assign 6 GiB by default. If UTM is currently set to 4096 MiB, try 4352 MiB (4.25 GiB) only if macOS has adequate headroom, then verify `MemTotal` after restart; otherwise use a larger-memory build host.

## Remaining blockers and next action

1. Adjust guest memory so Linux reports at least `MemTotal: 4194304 kB`; current is `4007372 kB`. Check the actual UTM Memory setting manually. For a 4096 MiB setting, 4352 MiB is a measured-gap-based first setting to test, only with adequate 8 GB Mac headroom.
2. Stop for explicit user approval before `sudo ./build/build-iso.sh --generate`.
3. After an approved build, verify ISO/checksum, inspect ARM64 UEFI boot entries, boot in UTM/hardware, test persistence and desktop integrations, and measure actual performance.
4. No disk installer is configured; compatibility remains unverified.

The expected image path is `output/KernelX-OS-1.0.0-arm64.iso`. This repository is at a configuration-complete, pre-build state, not an ISO release. DNS is healthy outside the sandbox; no network repair or ISO build command was run.
