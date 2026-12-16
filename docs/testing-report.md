# Testing report — 2026-12-15

## Lean base-image update — 2026-12-16

- Per the project's latest release selection, Firefox ESR is included as the default browser and Visual Studio Code remains outside the automatic desktop package list. The Microsoft repository source/staging path has been removed; target validation uses only Debian Trixie and security indexes.
- Developer-manager removal simulations now reject APT plans that would remove packages beyond the manager-owned profile packages.
- The prior package-addition measurements below are historical; the refreshed ARM64 package simulation and ISO-size/runtime effects still require validation and a new build.

## Release package additions — 2026-12-16

- Added Firefox ESR from Debian Trixie and Microsoft Visual Studio Code from Microsoft's signed ARM64 repository to the default desktop package manifest.
- The public signing key was fetched from Microsoft's official key URL and is staged from `config/vendor/`. Its SHA-256 is pinned in the validator. The root build staging step copies it and the repository list into `config/archives/` without overwriting differing existing files.
- Validation now refreshes Debian/security/Microsoft indexes in an isolated temporary APT state and simulates package resolution without host package installation or host source/index modification.
- Initial syntax pass succeeded: `logs/shell-syntax-release-software-20261216-101246.log`. Initial full validation did not complete: the candidate architecture query for Microsoft `code` used the host APT index rather than the isolated index. The lookup has been corrected; a complete rerun is pending.
- Current Microsoft ARM64 repository advertises VS Code `1.151.0-1797317939`, about 908 MiB installed. Firefox ESR package metadata reports about 281 MiB installed. The replacement image will be substantially larger than the previous image.
- No ISO build or cleanup of previous images/build state has occurred. The two prior ISO files remain preserved until replacement checksum and ISO checks pass.

## Verified

- Host platform: Debian GNU/Linux 13.8 Trixie, ARM64; 4 CPUs, 3.8 GiB RAM, 3.3 GiB swap.
- Phase 3 build dependencies: `scripts/dependency-check.sh` passed for `live-build`, `debootstrap`, `xorriso`, `squashfs-tools`, `grub-efi-arm64-bin`, `grub-common`, `dosfstools`, `mtools`, `rsync`, `build-essential`, `git`, `curl`, and `ca-certificates`. The original eight Phase 3 packages were installed and functionally tested as recorded in `logs/phase3-install.log`.
- Phase 4 acceptance: `scripts/test-dev-manager.sh` passed all 16 profile manifest/candidate/simulation checks plus manager help/menu/status, cancellation, repeatability, no-network/no-space, logging, conflict, already-installed, and no-package-state-change checks. Log: `logs/phase4-dev-manager-test.log`.
- Phase 5/6 assets: desktop script validates Xfce XML; artwork and required branding assets are staged. No target desktop has been booted.
- Phase 7/8: `scripts/validate-prebuild.sh` passed package-list syntax and ARM64 candidates for all 28 direct target packages, shell syntax/modes, XML/SVG parsing, live-build config generation in a temporary copy, and resolution of Debian Trixie, ARM64, ISO, UEFI GRUB, and SquashFS. A clean target simulation resolves 514 new packages with zero removals and no GCC/G++, language SDK, or optional developer profile packages. Debian's required Xfce session dependency pulls the `cpp` preprocessor package through `x11-xserver-utils`; `gcc-14-base` is also a runtime package in the dependency closure. Log: `logs/prebuild-validation.log`; clean dependency closure simulation: `logs/apt-target-simulation.log`.
- Resource snapshot: 52 GiB available disk, 3.82 GiB `MemTotal`, 4 CPU threads at validation. A clean-target APT simulation was performed with recommendations disabled and no removals. The build guard requires 20 GiB free disk and 4 GiB Linux-visible RAM; this is not benchmark-validated, and the current VM falls short.
- `output/KernelX-OS-1.0.0-arm64.iso` is absent. No optional language environments were installed by tests. No `lb build` or equivalent image generation was executed.

## Not verified

- Live-build stages beyond configuration, resulting ISO contents and size, UEFI firmware boot, LightDM/Xfce session behavior, audio/network hardware, persistence mounting, or target performance.
- GRUB/Plymouth appearance after boot and exact LightDM autologin ordering.
- Disk installer support; Debian Installer is deliberately disabled.

Tests are configuration and package simulations, not a substitute for a booted-image acceptance run.

## Continuation verification — 2026-12-15

- Rechecked Phase 1–4 evidence against `logs/system-audit.log`, `logs/phase3-install.log`, and `logs/phase4-dev-manager-test.log`; all 13 build-host packages remain installed. The new Phase 4 rerun passed all 16 profile simulations and safety tests with no package database changes: `logs/phase4-dev-manager-test-20261215-1540.log`.
- Host-level network checks confirm working DHCP/DNS and Debian HTTPS. The earlier DNS error was sandbox isolation; no network configuration was changed.
- Fixed a missing GRUB background: both themes referenced `splash.png` while only `splash.svg` existed. `scripts/apply-branding.sh` now stages the existing KernelX wallpaper; validation checks both theme references and exact image parity.
- No ISO generation, package installation, or target runtime test was performed.

## Network diagnosis and successful Phase 8 rerun — 2026-12-15

- Host network: `enp0s1` is up at `192.168.64.9/24`, with default gateway `192.168.64.1`. DHCP-managed `/etc/resolv.conf` points to `192.168.64.1` and `fe80::184a:53ff:fea0:da64%enp0s1`; `dhcpcd` is running. systemd-resolved and NetworkManager are not installed/active.
- The configured resolver, the link-local IPv6 resolver, and direct DNS queries to 1.1.1.1 and 8.8.8.8 resolve `deb.debian.org`. The gateway responds. Main and security Debian `InRelease` endpoints return HTTPS 200 over IPv4. IPv6 HTTPS has no default route and is unavailable; IPv4 access is healthy.
- Root cause of the earlier failure: sandbox network isolation. Host-level DNS succeeds, so no resolver, DHCP, or APT source configuration was changed. APT sources remain as configured; cached ARM64 package candidates resolve and HTTPS metadata is available.
- The final validator passed against the actual project tree after the RAM guard wording change. It confirms all 28 target package candidates, a clean APT simulation, host dependencies, generated ARM64/UEFI/SquashFS config, and 52 GiB actual project disk free. Logs: `logs/prebuild-validation-20261215-1618.log` and `logs/apt-target-simulation-20261215-1618.log`.
- Full raw DNS, gateway, IPv4/IPv6, HTTPS, APT source and candidate evidence is preserved in `logs/network-diagnostics-20261215-1616.log`.
- The build script compares `/proc/meminfo` `MemTotal` against 4,194,304 KiB (4 GiB). Current guest `MemTotal` is 4,007,372 KiB, short by 186,932 KiB (182.6 MiB). QEMU/OVMF is visible, but the UTM allocation slider is not accessible from the guest. The threshold is a conservative project guard, not a measured build requirement. On an 8 GB Mac, if the UTM slider is at 4096 MiB, 4352 MiB is a possible first setting only if host memory headroom is adequate; verify `MemTotal` after restart and avoid a default 6 GiB allocation.

## Final pre-build verification — 2026-12-15 16:27 +05:30

- Host: Debian GNU/Linux 13 (Trixie), ARM64/aarch64, kernel `6.12.121+deb13-arm64`; 4 online CPU threads; `MemTotal=6,060,104 KiB` (passes the `4,194,304 KiB` minimum); 51.9 GiB free on the project filesystem.
- All 13 dependencies in `config/package-lists/build-host.list` are installed; `scripts/dependency-check.sh` passed.
- `scripts/validate-prebuild.sh` passed. It resolved all 28 direct target packages to ARM64/`all` candidates and completed a clean APT simulation without removals or prohibited development toolchain packages. Shell syntax/modes, XML/SVG, GRUB splash references and image parity, staged manager/profile parity, and isolated `lb config` checks passed.
- The 16:27 configuration inspection recorded XZ level 3, which is superseded by the later SquashFS compatibility fix below. It also confirmed Debian Trixie ARM64 ISO, UEFI GRUB (secure boot auto), systemd, `kernelx` live account and persistence option, staged Xfce/X11 and LightDM desktop integration, and staged KernelX branding for desktop/login/OS release/GRUB/Plymouth. Debian Installer is disabled.
- Logs: `logs/system-resources-final-20261215-162733.log`, `logs/prebuild-final-20261215-162733.log`, `logs/apt-target-simulation-final-20261215-162733.log`.
- Git baseline was clean at commit `b1ab3fd`; only the three newly created logs are untracked artifacts. No ISO generation command, package installation, deletion, or overwrite occurred.
- Remaining: wait for explicit ISO-generation approval; after that, verify ISO contents/checksum, ARM64 UEFI boot, desktop/runtime behavior, persistence, and performance. Installer compatibility remains unverified.

## SquashFS compression failure and validation — 2026-12-15 16:50 +05:30

- `logs/build-20261215-164055.log` records the failure during `lb binary_rootfs`: live-build passed `-Xcompression-level 3` to XZ. Installed `squashfs-tools 4.6.1-1+b1` advertises only `-Xbcj` and `-Xdict-size` as XZ-specific options.
- Replaced the nonempty generic compression-level value with an explicit empty reset in `auto/config`, retaining XZ. The pre-build validator verifies installed XZ support and ensures the isolated generated config has an empty compression level.
- The failed run left chroot, binary, cache, and `.build` state. They were inspected and preserved; no clean, deletion, or rebuild was run.
- Final non-generating validation passed at 16:56 +05:30, including installed XZ capability checks, generated empty compression-level config, package simulations, and shell syntax. Logs: `logs/squashfs-failure-fix-20261215-165640.log`, `logs/shell-syntax-squashfs-20261215-165640.log`, `logs/prebuild-validation-squashfs-20261215-165640.log`, `logs/apt-target-simulation-squashfs-20261215-165640.log`.

## Latest resume failure — 2026-12-15 17:08 +05:30

- The complete `logs/build-20261215-170340.log` confirms the project-root working directory, then `installer` stage, a skipped `binary_chroot`, and the missing-source error in `binary_rootfs`.
- `.build/binary_chroot` predates the run and remains present. The installer driver restores its temporary nested chroot before binary stages; live-build's marker check trusts the marker and skips recreating `chroot/chroot`. With `LB_BUILD_WITH_CHROOT=true`, binary_rootfs invokes mksquashfs inside the outer chroot with source `/chroot`; the expected host path `/home/debian/KernelX/chroot/chroot` is absent.
- Added an automatic marker guard to the gated build script: after `auto/config`, it archives the stale marker only if the marker exists and `chroot/chroot` is absent. The approved gated command is documented in `docs/build-instructions.md`. No state was changed in this investigation. Non-generating validation passed; evidence: `logs/build-resume-diagnostics-20261215-170839.log` and `logs/prebuild-validation-resume-20261215-170839.log`.
- Follow-up guard in `build/build-iso.sh` preserves the stale marker under a unique archive name when the nested source is absent. Shell syntax and complete non-generating validator pass. The attempted sudo build could not start because sudo authentication is unavailable in this environment; no state changed. Logs: `logs/build-recovery-followup-20261215-171401.log`, `logs/shell-syntax-recovery-20261215-171401.log`, `logs/prebuild-validation-recovery-20261215-171401.log`, `logs/apt-target-simulation-recovery-20261215-171401.log`.

## Missing kernel build recovery validation — 2026-12-15

- Latest failure evidence: `logs/build-20261215-171456.log` ended in `binary_linux-image` because `chroot/boot/vmlinuz-*` was absent. The same run reused stale chroot/package-install markers and packed a 61,607,936-byte filesystem with about 8,007 entries.
- The guarded build entry point detects a marked-complete kernel stage with no kernel in either supported chroot location, then archives active chroot/installer/binary markers and any binary rootfs cache. It preserves these files while letting live-build repeat incomplete stages.
- `bash -n` passed. The complete non-generating validator passed at 17:46 +05:30: ARM64 package candidates, host dependency checks, clean APT simulation, SquashFS 4.6.1 XZ capability, resolved live-build config and desktop/branding assets. Logs: `logs/shell-syntax-kernel-missing-20261215-174631.log`, `logs/prebuild-kernel-missing-20261215-174631.log`, and `logs/apt-simulation-kernel-missing-20261215-174631.log`.
- ISO retry is pending because this session has no interactive sudo authentication. The attempted command exited before the build script ran; see `logs/build-launch-auth-20261215-174911.log`. No `lb clean` or build-state deletion was performed.

## ISO stage resume failure — 2026-12-16

- `logs/build-20261216-093201.log` shows all prior image stages skipped and `binary_iso` skipped as already done; the wrapper then failed because the root-level ISO was absent. The retained marker was stale because the previous wrapper had moved the completed ISO into `output/`.
- `build/build-iso.sh` now preserves the stale `.build/binary_iso` marker under a unique archive name when the expected root-level ISO is missing, so live-build reruns ISO generation from the retained `binary/` tree.
- The previous ISO remains in `output/archive/20261216-093155/`; no build state was cleaned or deleted. Shell syntax and the complete non-generating validator passed at 09:36 +05:30. Logs: `logs/shell-syntax-iso-stage-20261216-093556.log`, `logs/prebuild-iso-stage-20261216-093556.log`, and `logs/apt-simulation-iso-stage-20261216-093556.log`. Rebuild results are pending an authenticated sudo terminal.
