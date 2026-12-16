# Build instructions

The project targets a Debian 13 Trixie ARM64 build host. `config/package-lists/build-host.list` records host-only tools. `scripts/dependency-check.sh` verifies them. `build/prepare-build.sh` stages the developer manager and performs non-generating preparation.

Run non-generating validation with:

```sh
./scripts/validate-prebuild.sh
```

The validator checks configuration, ARM64 package candidates, isolated Debian APT indexes, dependency simulation, shell syntax and modes, desktop XML/SVG, dependency tools, staged developer-manager parity, and UEFI/SquashFS settings resolved by `lb config` in a temporary directory. Firefox ESR is installed from Debian; no third-party package repository or heavyweight editor is included. APT simulations use temporary indexes and do not change host package state. The validator checks the installed `mksquashfs` XZ option list and rejects the unsupported generic compression-level option. It does not invoke `lb build`. Set `KERNELX_VALIDATION_LOG` and `KERNELX_APT_SIMULATION_LOG` to save new logs without replacing the default historical paths.

## SquashFS compression compatibility and recovery

The root filesystem uses XZ compression. Do not set a nonempty `--chroot-squashfs-compression-level` for XZ: Debian live-build passes a nonempty value to mksquashfs as `-Xcompression-level`, but Debian 13's `squashfs-tools` 4.6.1 does not implement that option for XZ. KernelX passes the level option with an empty value to clear any stale generated setting; live-build then passes no level flag to mksquashfs. Its XZ-specific options are `-Xdict-size` and `-Xbcj`; KernelX leaves XZ options at the tool-supported defaults. The pre-build validator checks both the installed XZ options and the generated live-build config.

The failed attempt on 2026-12-15 stopped at `lb binary_rootfs` before creating `binary/live/filesystem.squashfs`. It left an installed chroot and cached packages. Keep `chroot/`, `binary/`, `cache/`, and `.build/`; do not clean or remove them automatically. After explicit build approval, use the gated `sudo ./build/build-iso.sh --generate` entry point. It reruns `auto/config` from the corrected source configuration before invoking live-build, which should let live-build reuse valid completed stages and caches. If it cannot resume, stop and review the error; any `lb clean`, state-directory removal, or cache purge requires a separate approval because it discards the prepared chroot/cache and may require lengthy reinstallation/downloads.

The gated command is `sudo ./build/build-iso.sh --generate`. It requires at least 20 GiB free disk, a Debian 13 ARM64 host, working Debian mirrors, and `MemTotal >= 4 * 1024 * 1024` KiB. The current guest passed resource checks with 45.3 GiB free disk and 5.8 GiB RAM at 09:47. If the release ISO already exists, the script requires its checksum sidecar, verifies the checksum and UEFI metadata, then archives the pair under `output/archive/` before rebuilding. A pre-existing root-level `live-image-arm64.iso` stops the build before the release is archived. The script writes a build log.

After a real image exists, use `build/validate-iso.sh output/KernelX-OS-1.0.0-arm64.iso` and test boot in UTM/hardware. `build/create-checksum.sh` prepares a SHA-256 sidecar; `build/verify-checksum.sh` checks a supplied checksum. Neither checksum generation nor image verification is run against a nonexistent ISO.

### Resume after the 2026-12-15 `binary_rootfs` missing-source failure

The failure is caused by a stale `.build/binary_chroot` completion marker: the installer stage restores `chroot/` to its non-nested layout, then the marker makes live-build skip recreating `chroot/chroot`, which `binary_rootfs` requires when `LB_BUILD_WITH_CHROOT=true`. The gated build script now checks for this exact marker/output mismatch after running `auto/config`. If found, it moves the marker to a unique `.stale-*` name (preserving it for inspection) before running `lb build`, so live-build recreates the nested source in stage order.

```sh
sudo ./build/build-iso.sh --generate
```

This command generates the ISO and changes active stage state, so it still requires explicit approval. In the stale-marker case, the script preserves the old marker under a unique `.stale-*` name and does not remove `chroot/` or `cache/`; if the retried stage reports another problem, stop before broader cleanup.

### Resume after a root filesystem with no kernel

A prior attempt recorded in `logs/build-20261215-171456.log` failed in `binary_linux-image` with `cp: cannot stat 'chroot/boot/vmlinuz-*'`. The log and current state showed that stale chroot/package completion markers had skipped kernel installation, allowing an incomplete root filesystem to be packed. The guarded build script checks the configured Linux-package and kernel-stage state after refreshing `auto/config`. If the marker exists but no kernel exists in either supported chroot boot path, it moves active chroot, installer, and binary stage markers and any binary rootfs cache to unique `.stale-incomplete-kernel-*` names. The files remain available for inspection, and live-build can rerun the incomplete stages. Existing chroot, binary, and cache directories are not deleted. Resume only through the guarded build entry point; do not run `lb clean` or remove preserved state.

Shell syntax and the complete non-generating validator passed at 17:46 +05:30. Timestamped evidence is listed in `BUILD_STATUS.md`. The build wrapper attempt exited at sudo before the script ran because interactive authentication is unavailable; see `logs/build-launch-auth-20261215-174911.log`. Resume in an authenticated terminal with `sudo ./build/build-iso.sh --generate`.

### Resume when live-build skips ISO creation

If the wrapper reports that live-build completed but `live-image-arm64.iso` is missing, inspect the log for `Skipping binary_iso, already done`. The wrapper moves a completed root-level ISO into `output/`, while live-build retains `.build/binary_iso`; a retry can therefore trust a stale marker and skip recreating the file. The guarded build script now archives that marker when it exists but the expected root-level ISO does not, preserving it for review and allowing `binary_iso` to run again over the retained `binary/` tree. Keep the archived prior ISO and checksum under `output/archive/`; do not clean the build tree.

After shell syntax and non-generating validation pass, retry from the project root in a sudo-authenticated terminal:

```sh
sudo ./build/build-iso.sh --generate
```
