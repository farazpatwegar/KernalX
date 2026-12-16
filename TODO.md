# KernelX OS project plan

## Current release work — 2026-12-16

- [x] Include Firefox ESR as the default browser and keep Visual Studio Code out of the default desktop package set.
- [x] Remove the unused Microsoft repository source/staging path; validate target packages against Debian indexes only.
- [x] Ignore archived release ISO artifacts in Git while retaining them until replacement verification.
- [ ] Rerun shell syntax checks and complete non-generating pre-build validation for the lean package set.
- [ ] Build the replacement ISO from current source with the authenticated root build command; preserve chroot/cache and review any resumed-stage errors.
- [ ] Verify ISO, checksum, ARM64 UEFI boot, automatic live login, guided installer account creation, Firefox ESR launch, and optional developer tools; then remove only the superseded archived ISO and checksum files.
- [ ] Record installed-size and runtime results before calling the image production-ready.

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
4. Rebuild and verify the newly enabled ARM64 live installer, then complete account/disk-install and runtime acceptance tests.

The expected output is `output/KernelX-OS-1.0.0-arm64.iso`. No ISO exists and no ISO generation command has been run.

## Final pre-build verification update — 2026-12-15 16:27 +05:30

- [x] Current host resource gates: ARM64, 4 CPU threads, 51.9 GiB free disk, `MemTotal=6,060,104 KiB` (threshold: 4,194,304 KiB).
- [x] All 13 host build dependencies installed; complete non-generating pre-build validator passed, including 28 ARM64/`all` target candidates, clean target APT simulation, desktop/branding/GRUB checks, and isolated ARM64 UEFI live-build configuration.
- [x] Timestamped evidence saved to `logs/system-resources-final-20261215-162733.log`, `logs/prebuild-final-20261215-162733.log`, and `logs/apt-target-simulation-final-20261215-162733.log`.
- [ ] Rebuild after the login and installer changes; verify checksum, ARM64 UEFI boot, user-selected account setup, disk installation, branding, persistence, and runtime performance.
- [ ] Installer support remains unverified and disabled.

The earlier note that the guest was below the RAM minimum is historical and superseded by this measurement. No build was started.

## Autologin validation follow-up — 2026-12-15 16:34 +05:30

- [x] Confirmed ripgrep package and PATH availability; no host installation was needed. The project host dependency declaration was added in the final issue-fix follow-up below.
- [x] Confirmed `live-config` plus `boot=live components username=kernelx` creates the selected live account, and LightDM has matching immediate Xfce autologin settings.
- [x] Strengthened `scripts/validate-prebuild.sh` to check these settings and the actual generated/parsed isolated live-build boot command line. Full validator and shell syntax checks pass.
- [x] Saved timestamped environment, syntax, pre-build, and APT simulation logs (listed in `BUILD_STATUS.md`).
- [ ] After separate ISO-generation approval, verify actual first-boot graphical autologin. No ISO generation was performed in this validation pass.

## Final issue fixes and rerun — 2026-12-15 16:36 +05:30

- [x] Added `ripgrep` to host build dependency metadata, verification, and installation helper; the validator now reports clearly if `rg` is missing. It was already installed and in PATH on this host.
- [x] Strengthened user/autologin validation through the generated live-build config and matching LightDM settings; the existing boot configuration already sets up `kernelx` using live-config.
- [x] Shell syntax, all 14 build dependencies, and the complete non-generating validator pass. Timestamped logs are listed in `BUILD_STATUS.md`.
- [ ] Actual first-boot GUI login remains to be confirmed after separately approved ISO generation.

## SquashFS build failure follow-up — 2026-12-15 16:50 +05:30

- [x] Traced `-Xcompression-level` to live-build's unconditional mapping of its generic compression-level setting; mksquashfs 4.6.1 does not support it for XZ.
- [x] Replaced the nonempty level with an empty reset value while retaining XZ; added tool-capability/configuration checks to the non-generating validator.
- [x] Documented state reuse and approval-required cleanup recovery; no build state was removed.
- [ ] Retry the gated ISO build only after approval. If retained state cannot resume, stop and request approval before cleaning it.

- [x] Final shell syntax and complete non-generating pre-build validation passed with existing build state retained. Final timestamped evidence is listed in `BUILD_STATUS.md`.

## Latest build resume failure — 2026-12-15 17:08 +05:30

- [x] Root cause: `.build/binary_chroot` from the earlier attempt persists, while the installer stage restores the layout and removes `chroot/chroot`; the marker then causes live-build to skip recreating the nested SquashFS source.
- [x] Confirmed current working directory is the project root, top-level chroot exists, nested source does not, and caches/build state were preserved. Non-generating validation passes.
- [x] Added a gated-build preflight that archives the stale marker only when the nested source is missing, allowing live-build to recreate it.
- [ ] Run `sudo ./build/build-iso.sh --generate` in a sudo-enabled shell; the current environment could not authenticate sudo. No build or state mutation occurred here.
- [x] Added a build-script guard to archive only a stale `binary_chroot` marker when its required nested chroot is absent; shell syntax and non-generating validation pass.
- [ ] Run `sudo ./build/build-iso.sh --generate` in a shell with working sudo authentication to verify the full image build. The attempted command here stopped at sudo before changing state.

## Build continuation — missing kernel recovery

- [x] Diagnose the 2026-12-15 17:16 failure: stale chroot and package stage markers skipped kernel installation, leaving `/boot` empty after an incomplete rootfs was packed.
- [x] Add a preservation-only recovery guard to `build/build-iso.sh`; it archives stale active stage markers and any rootfs cache when the kernel stage is marked complete but no configured kernel exists.
- [x] Shell syntax and complete non-generating pre-build validation pass. Timestamped logs are listed in `BUILD_STATUS.md`.
- [ ] Retry the guarded ISO build from a sudo-authenticated terminal; the attempt from this session stopped at sudo before script execution (`logs/build-launch-auth-20261215-174911.log`). Inspect the kernel/rootfs stages, then verify the ISO and checksum. No `lb clean` or stale-state deletion.

## ISO output stage recovery — 2026-12-16

- [x] Diagnose the latest retry: `.build/binary_iso` was stale after the wrapper moved the previous image from the project root to `output/`, so live-build skipped ISO creation.
- [x] Add a guarded marker archive in `build/build-iso.sh` when the root-level image is missing; preserve the marker and let live-build rerun the ISO stage from `binary/`.
- [x] Shell syntax and complete non-generating validation pass; timestamped logs are listed in `BUILD_STATUS.md`.
- [ ] Retry `sudo ./build/build-iso.sh --generate` in an authenticated terminal. The new guard archives the stale ISO marker; verify the resulting ISO and checksum.
