# Build status

Updated: 2026-12-16 (existing release guard follow-up)

## Current release rebuild

- Owner authorized replacing the older image with a new release build. Two earlier ISO copies are preserved under `output/archive/20261216-093155/` and `output/archive/20261216-094709/` until a replacement passes checksum and ISO validation.
- Per the project's latest release selection, Firefox ESR is included as the default browser and Visual Studio Code remains excluded from the desktop package set. The Microsoft repository source and build staging path have been removed; the base image uses Debian repositories only. Optional terminal editors are available through `kernelx-dev install editors`.
- Historical package metadata indicated about 908 MiB installed for VS Code and 281 MiB for Firefox ESR. Only VS Code is excluded now; the new target package closure and resulting ISO size have not yet been measured.
- The previous validator result used the earlier package set. Rerun it against the current manifest; it now verifies Firefox is selected, VS Code is excluded, stale Microsoft repo files are absent, and uses isolated Debian Trixie/security indexes only.
- A Debian build attempt at 11:39 stopped in `lb chroot_install-packages`: APT could not verify the stale Microsoft repository certificate, then live-build failed with `Unable to locate package code`. The current checkout contains Firefox ESR, no `code` package declaration, and no Microsoft archive source; the reported build therefore used stale or unsynchronized inputs. The validator now scans all package-list variants and staged archive source files for those leftovers.
- `output/archive/` is now ignored by Git. Older ISO files are retained until a replacement has been built and verified, then only those prior ISO/checksum artifacts will be removed as requested.
- Shell syntax passed for earlier source state. The latest lightweight manager safety and package-set edits still require current validation.
- No new ISO was produced. Keep the failed build's `chroot/`, `cache/`, and `.build/` state; synchronize the current project files to that Debian ARM64 host and rerun validation before resuming the build.
- A subsequent build attempt at 14:14 stopped during pre-build validation because an ISO already existed. The validator now permits that; the explicit build wrapper verifies and archives a complete existing ISO/checksum pair before rebuilding. It refuses incomplete or invalid pairs, and checks for a root-level intermediate ISO before archiving to avoid moving the release when the build cannot proceed.
- The follow-up scripts pass Bash syntax and whitespace checks. A temporary ISO fixture verified legacy absolute-path checksums, portable basename sidecars, and checksum verification after relocation. The actual Debian ARM64 validator/build still needs to run on the target host.

## Current blockers

1. Synchronize the current source to the Debian ARM64 build host, run branding cleanup, and pass the non-generating validator.
2. Resume the gated ISO build in an authenticated root session; do not clear retained caches or build state.
3. Boot, login/autologin, installer, Firefox ESR launch, optional developer tools, and checksum verification remain pending a new image.

## Current state

- Phases 1–4 have historical evidence in `logs/system-audit.log`, `logs/phase3-install.log`, and `logs/phase4-dev-manager-test.log`. Current checks confirm Debian 13 ARM64 and all declared build-host dependencies installed.
- The earlier DNS failure was caused by sandbox network isolation: sandboxed `getent`, DNS and HTTPS calls failed, while host-level checks show the DHCP-provided resolvers and gateway are healthy. No network configuration was changed. The live resolver is managed by `dhcpcd` on `enp0s1`; NetworkManager and systemd-resolved are not installed/active. Detailed evidence: `logs/network-diagnostics-20261215-1616.log`.
- Phase 4 Developer Manager acceptance passes: all 16 profile candidate/simulation checks, interactive/help/list/status, cancellation, network/disk failures, already-installed and conflict checks, logging, repeatability, and unchanged package database. Current run: `logs/phase4-dev-manager-test-20261215-1540.log`.
- Phase 5 desktop configuration is staged for new live users through `/etc/skel`; Xfce 4.20, X11, LightDM autologin, Nord GTK styling, Papirus, JetBrains Mono, Plank startup, Thunar/GVfs, NetworkManager applet, PipeWire audio, and Xfce power/notification integration are selected.
- Phase 6 original KernelX branding is staged for desktop, login screen, OS release/system information, GRUB, and Plymouth. Continuation review found GRUB themes referenced a missing `splash.png`; `scripts/apply-branding.sh` now stages the KernelX wallpaper at that path, and validation checks both references and image parity.
- Phase 7 live-build inputs now enable Debian Installer live mode on ARM64, UEFI GRUB, a `kernelx` live account in both normal and fail-safe boot entries, persistence readiness, systemd, and XZ SquashFS. Debian Live creates the live account at boot with default password `live`; LightDM autologin and greeter logo use KernelX assets. The installer is expected to prompt for an installed-system account and disk configuration.
- KernelX visual identity now covers GRUB and installer menu labels, LightDM logo/background, `/etc/issue`, OS release display name, and Plymouth. Debian remains recorded as the underlying package base and compatibility family.
- The updated non-generating validator passed at 09:47 +05:30, including ARM64 package candidates, APT simulation, generated `LB_DEBIAN_INSTALLER=live` config, matching normal/fail-safe usernames, icons and branding inputs, and build resources. Logs: `logs/prebuild-login-installer-20261216-094730.log` and `logs/apt-simulation-login-installer-20261216-094730.log`; shell syntax evidence is in `logs/shell-syntax-login-installer-20261216-094651.log`.
- Phase 9 package/service choices are minimized and the resource/performance report separates measurements from expected effects. Target runtime performance is not measured.
- Phase 10 release documentation and checklist are complete for pre-build status.
- The updated configuration has not yet been built. Previous ISO artifacts are preserved under `output/archive/`; the release path is clear for the next build.

## Verified host and validation results

- Host: Debian GNU/Linux 13.8 (Trixie), ARM64 (`arm64` / `aarch64`), kernel `6.12.121+deb13-arm64`.
- Installed dependencies: live-build, debootstrap, xorriso, squashfs-tools, grub-efi-arm64-bin, grub-common, dosfstools, mtools, rsync, build-essential, git, curl, ca-certificates. Host-level dependency and DNS checks pass when run outside the network-isolated sandbox.
- Automatic target list: 28 direct packages resolve to Debian Trixie candidates for `arm64` or `all`; a clean-state APT simulation resolves 514 new packages with zero removals. No GCC/G++, SDK, or optional developer-profile packages are in the target closure; Debian's Xfce session hard-dependency brings the `cpp` preprocessor package (and `gcc-14-base` runtime package) transitively.
- Shell syntax, executable modes, desktop XML, branding SVG, profile manifests, GRUB theme inputs, and generated live-build configuration were checked. `lb config` in an isolated temporary tree resolves `arm64`, `iso`, `grub-efi`, UEFI secure boot auto mode, and SquashFS; it does not execute `lb build`.
- Current build snapshot (16:08): 4 CPU threads, 3.8 GiB RAM (`MemTotal=4,007,372 KiB`, `MemAvailable=3,489,744 KiB`) and 52 GiB free project disk. Disk exceeds the 20 GiB minimum. The RAM guard is an exact 4 GiB Linux-visible threshold (`4,194,304 KiB`), not 4 decimal GB. Current guest memory is short by 182.6 MiB. QEMU/OVMF identifies the VM, but the UTM slider value cannot be queried from Debian. On the 8 GB Mac, do not assign 6 GiB by default. If UTM is currently set to 4096 MiB, try 4352 MiB (4.25 GiB) only if macOS has adequate headroom, then verify `MemTotal` after restart; otherwise use a larger-memory build host.

## Remaining blockers and next action

1. Rebuild from the updated source with `sudo ./build/build-iso.sh --generate`; the wrapper preserves/reopens stale installer, GRUB, and ISO stages.
2. Verify the new ISO and checksum, inspect ARM64 UEFI/installer menu entries, and boot-test normal Live, fail-safe Live, and the graphical installer in UTM or hardware.
3. Confirm the installer creates a user-selected account, installs to a disposable target, and boots the installed system with KernelX branding; test persistence and desktop integrations.
4. Measure actual boot time, idle RAM/CPU/services, and final installed behavior before calling the image production-ready.

The next expected image path is `output/KernelX-OS-1.0.0-arm64.iso`. This is still a release candidate: the current source changes and installer require a fresh ISO and real ARM64 boot/install acceptance tests.

## Final pre-build verification — 2026-12-15 16:27 +05:30

- Fresh host inspection: Debian 13 Trixie, ARM64/aarch64, kernel `6.12.121+deb13-arm64`, 4 online CPU threads, 64 GiB virtual disk (59 GiB mounted root), 51.9 GiB free project space, and `MemTotal=6,060,104 KiB`. The host exceeds the required `4,194,304 KiB` threshold by 1,865,800 KiB; RAM is no longer a blocker.
- `scripts/dependency-check.sh` passed: all 13 declared build-host dependencies are installed.
- `scripts/validate-prebuild.sh` passed against the actual project tree. All 28 direct target packages resolve to ARM64/`all` candidates; clean APT target simulation has no removals and no disallowed development toolchain; shell syntax/modes, XML/SVG, staged developer-manager/profile parity, and isolated `lb config` checks passed.
- The 16:27 configuration review historically recorded XZ level 3; the later SquashFS failure update below supersedes that setting. Debian Trixie ARM64 ISO, GRUB EFI with secure-boot auto configuration, systemd, live user `kernelx`, persistence boot option, and disabled Debian Installer remain as configured. Xfce/X11, LightDM autologin, NetworkManager, PipeWire, Nord/Papirus/JetBrains Mono/Plank desktop inputs and KernelX desktop/login/OS-release/GRUB/Plymouth branding inputs are staged. Both GRUB themes resolve to the staged KernelX wallpaper.
- Git baseline before creating these reports was clean at `b1ab3fd` (`main` tracking `origin/main`). Three new timestamped validation logs are now untracked: `logs/system-resources-final-20261215-162733.log`, `logs/prebuild-final-20261215-162733.log`, and `logs/apt-target-simulation-final-20261215-162733.log`.
- No ISO exists. No `lb build`, `sudo ./build/build-iso.sh --generate`, package installation, or project-file deletion/overwrite was performed.

## Remaining gates

1. Explicit approval is still required before ISO generation.
2. ISO contents, checksum, ARM64 UEFI boot, desktop/runtime integrations, persistence, and target performance cannot be verified until after an approved build.
3. Debian Installer remains disabled pending separate compatibility validation.

This run supersedes earlier resource snapshots in the historical entries above; current measured RAM and disk both pass the project build guards.

## Autologin and validator follow-up — 2026-12-15 16:34 +05:30

- Ripgrep is installed (`ripgrep 14.1.1-1+b4`) and available from the current `PATH` (`/usr/bin/rg` and `/bin/rg`; the Codex runtime also resolves its bundled `rg`). The reported `rg: command not found` could not be reproduced in this environment; no host package installation or PATH mutation was needed. It is now explicitly declared as a project host dependency in the follow-up below.
- The validator expected the literal setting `autologin-user=kernelx`. It already existed in the `[Seat:*]` section of `config/includes.chroot/etc/lightdm/lightdm.conf.d/50-kernelx-live.conf`; the check passes. LightDM also specifies immediate autologin (`autologin-user-timeout=0`) and the Xfce session.
- `config/package-lists/base.list` includes `live-config`; `auto/config` passes `boot=live components username=kernelx` and the quoted full name. Debian Live's `components` option runs all components, including user-setup, and `username=` selects the live account. The GRUB/live-build output keeps the full-name quotes correctly escaped. The validator now checks these source settings, LightDM seat/user/timeout/session, and the serialized and parsed isolated `config/binary` boot line. No `auto/config` setting needed changing.
- Final shell syntax checks passed for all project shell entry points. The complete `scripts/validate-prebuild.sh` passed, including package candidates/simulation, XML/SVG, staged integrations, and isolated live-build configuration.
- Timestamped logs: `logs/prebuild-environment-20261215-163429.log`, `logs/shell-syntax-20261215-163429.log`, `logs/prebuild-validation-20261215-163429.log`, and `logs/apt-target-simulation-20261215-163429.log`.
- No ISO was generated. First-boot behavior is configured and statically validated; actual graphical boot confirmation remains pending an ISO and a later approved boot test.

## Final issue fixes and rerun — 2026-12-15 16:36 +05:30

- Ripgrep is now explicitly declared as a host-only build dependency in `config/package-lists/build-host.list`, `scripts/dependency-check.sh`, and `scripts/install-build-dependencies.sh`. The validator reports a clear missing-ripgrep prerequisite before running checks. The current host already had ripgrep installed and in `PATH`; no package installation or PATH mutation was needed.
- The validator now checks the full live account/autologin configuration: `live-config` is selected; `boot=live components username=kernelx` is configured; generated `config/binary` preserves and parses the quoted live-user full name; and LightDM has `[Seat:*]`, `autologin-user=kernelx`, zero timeout, and `user-session=xfce`. `auto/config` did not require a change; its existing escaped fullname is required to preserve quotes in generated live-build config.
- Shell syntax checks for all scripts/config entry points passed. `scripts/dependency-check.sh` reports all 14 build-host dependencies installed. The complete non-generating validator passed, including 28 target package candidates, clean APT simulation, and isolated live-build configuration.
- Final logs: `logs/prebuild-environment-20261215-163600.log`, `logs/shell-syntax-20261215-163600.log`, `logs/prebuild-validation-20261215-163600.log`, `logs/apt-target-simulation-20261215-163600.log`.
- ISO generation was not run. First-boot configuration is validated statically; actual graphical autologin still needs a boot test after ISO generation is separately approved.

## SquashFS compressor failure and fix — 2026-12-15 16:50 +05:30

- Failure source: `logs/build-20261215-164055.log` shows `lb binary_rootfs` failing before filesystem image creation. The failed generated config contained `LB_CHROOT_SQUASHFS_COMPRESSION_TYPE="xz"` and `LB_CHROOT_SQUASHFS_COMPRESSION_LEVEL="3"`. Debian live-build's installed `/usr/lib/live/build/binary_rootfs` unconditionally turns any nonempty level into `-Xcompression-level 3`; this is not valid for the selected XZ compressor.
- Installed SquashFS is `1:4.6.1-1+b1` (mksquashfs 4.6.1). Its advertised XZ options are `-Xbcj` and `-Xdict-size`; XZ does not support `-Xcompression-level`.
- Reproducible fix: replaced the nonempty `--chroot-squashfs-compression-level 3` with an explicit empty value in `auto/config`. This clears a stale generated level while causing live-build to pass no level flag to mksquashfs. XZ remains selected with tool-supported defaults. The pre-build validator reads installed mksquashfs XZ options and verifies the isolated generated config has an empty level.
- No build state was deleted or cleaned. Existing state is approximately 3.6 GiB `chroot/`, 1.2 GiB `cache/`, 8 KiB `binary/` (only a `live/` directory, no `filesystem.squashfs`), and `.build/` markers through `binary_chroot` but not `binary_rootfs`. The current generated `config/chroot` still reflects the failed attempt until `auto/config` is run; the gated build entry point runs it before any build. Retaining these dirs should allow completed stages and package caches to be reused. If resumption fails, stop before any clean/purge and get approval.
- Build docs and status records describe the failure and recovery. No retry, `lb build`, gated ISO command, or cleanup was performed.

- Final non-generating verification passed at 16:56 +05:30 after accounting for the retained failed-build tree. XML validation remains active for KernelX-authored config/branding files and excludes unpacked Debian package payloads under `chroot/`; the XZ check rejects only a nonempty generated compression level. The isolated `lb config` output selected XZ and cleared the stale level. Logs: `logs/squashfs-failure-fix-20261215-165640.log`, `logs/shell-syntax-squashfs-20261215-165640.log`, `logs/prebuild-validation-squashfs-20261215-165640.log`, `logs/apt-target-simulation-squashfs-20261215-165640.log`.

## Latest build failure: stale binary chroot stage marker — 2026-12-15 17:08 +05:30

- Complete latest log: `logs/build-20261215-170340.log`. `build/build-iso.sh` line 22 runs `cd "$ROOT_DIR"`, so the live-build working directory was `/home/debian/KernelX`; no working-directory bug was found.
- Log stage order: `installer` ran first. Its `installer_chroot` stage temporarily nests the rootfs, and the installer driver then moves `chroot/chroot` back to `chroot` and removes the installer marker. Next, `binary_chroot` logged “Skipping binary_chroot, already done”; `.build/binary_chroot` is still timestamped 16:45 from the preceding attempt. Live-build's `Check_stagefile` skips any existing marker unless forced and does not verify the corresponding output directory exists.
- `config/binary` has `LB_BUILD_WITH_CHROOT="true"`. `binary_rootfs` then calls `Chroot chroot "... mksquashfs chroot filesystem.squashfs ..."`, which expects `/chroot` inside the outer build chroot, physically `/home/debian/KernelX/chroot/chroot`. That directory is absent; `binary/chroot` is also absent. The top-level `/home/debian/KernelX/chroot` exists (378 MiB), but it is not the nested SquashFS source. `binary/` is 8 KiB and has no filesystem image; `cache/` is 1.2 GiB.
- Root cause: the persisted `.build/binary_chroot` success marker is stale after a failed/incomplete prior attempt and the installer stage's intentional restore. It makes the next build skip recreating the required nested chroot. This is a stage-resume/output inconsistency, not an XZ option issue or wrong cwd.
- The gated build script now checks for the exact stale-marker/missing-nested-chroot condition after `auto/config`; it moves only the stale marker to a unique `.stale-*` name, preserving it, then lets `lb build` recreate the nested copy. No marker, directory, chroot, or cache was changed during this investigation. The approved build command is `sudo ./build/build-iso.sh --generate`. An attempt to launch it here stopped at sudo authentication before any mutation; run it in a sudo-enabled shell. If further corruption appears, stop before any broader cleanup.
- Non-generating validation passed at 17:08 +05:30. Logs: `logs/build-resume-diagnostics-20261215-170839.log`, `logs/prebuild-validation-resume-20261215-170839.log`, and `logs/apt-target-simulation-resume-20261215-170839.log`. No build, clean, deletion, or overwrite was performed.

- Follow-up: added a guarded recovery to `build/build-iso.sh` that archives the stale marker only when the nested source is missing. `bash -n` and the complete non-generating validator pass. Attempting the approved gated command here failed at `sudo` authentication before `mv` ran, so the stale marker and all build state remain untouched. Latest logs: `logs/build-recovery-followup-20261215-171401.log`, `logs/shell-syntax-recovery-20261215-171401.log`, `logs/prebuild-validation-recovery-20261215-171401.log`, and `logs/apt-target-simulation-recovery-20261215-171401.log`.

## Missing-kernel build recovery — 2026-12-15 17:47:15 IST

- Latest attempt `logs/build-20261215-171456.log` completed `binary_rootfs` but failed in `binary_linux-image`: `cp: cannot stat 'chroot/boot/vmlinuz-*'`. The root chroot's `/boot` was empty; the generated squashfs was 61,607,936 bytes and contained about 8,007 entries, consistent with stale chroot and package-install markers skipping required stages.
- `build/build-iso.sh` now detects an existing kernel stage marker when configured Linux packages are enabled but neither supported chroot location contains `vmlinuz-*`. It archives active chroot, installer, and binary markers plus any `cache/binary_rootfs` under unique `.stale-incomplete-kernel-*` names. This preserves the old markers/cache and permits live-build to rerun package/kernel installation and regenerate rootfs. No chroot, binary, or cache directory is deleted.
- Shell syntax passed. The complete non-generating validator passed at 17:46 +05:30, including package candidates, host dependencies, installed SquashFS XZ support, generated live-build configuration, XML/SVG, desktop/branding and resource checks. Logs: `logs/shell-syntax-kernel-missing-20261215-174631.log`, `logs/prebuild-kernel-missing-20261215-174631.log`, and `logs/apt-simulation-kernel-missing-20261215-174631.log`.
- A subsequent guarded build launch exited before script execution: this session runs as `debian` (UID 1000), and sudo requires an interactive password. No build state changed. Evidence: `logs/build-launch-auth-20261215-174911.log`. The guarded build has not been retried; current output and build state remain preserved.

## ISO output stage resume failure — 2026-12-16 09:32 +05:30

- The release ISO had been moved into `output/archive/20261216-093155/` with its checksum preserved before the retry. The latest log, `logs/build-20261216-093201.log`, shows `lb binary_iso` skipped because `.build/binary_iso` was marked complete, then the wrapper failed because `/home/debian/KernelX/live-image-arm64.iso` was absent.
- Root cause: the prior successful wrapper moved live-build's root-level ISO into `output/`, but retained the `binary_iso` completion marker. On retry, live-build trusted the marker and skipped recreating the root-level output.
- Added a preservation guard to `build/build-iso.sh`: when `.build/binary_iso` exists but `live-image-arm64.iso` does not, archive the marker under a unique name before `lb build`. live-build will then rerun only its ISO stage over the retained `binary/` tree; no ISO, chroot, cache, or other build state is deleted.
- The original ISO is retained in the timestamped archive. Shell syntax and the complete non-generating validator passed at 09:36 +05:30. Logs: `logs/shell-syntax-iso-stage-20261216-093556.log`, `logs/prebuild-iso-stage-20261216-093556.log`, and `logs/apt-simulation-iso-stage-20261216-093556.log`. The corrected retry still requires an interactive sudo terminal.
