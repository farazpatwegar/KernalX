# Build and release guide

This guide covers building the KernelX OS ARM64 release candidate from a clean source checkout, validating the resulting image, and deciding whether it is ready to publish. A successful build alone does **not** make a release: ARM64 boot, installer, and installed-system acceptance tests are still required.

## 1. Build host

Use Debian 13 Trixie on ARM64, either on hardware or in a Linux virtual machine. The build scripts require:

- ARM64 (`arm64`) architecture and Debian 13 (`trixie`).
- Working DNS and access to Debian package mirrors.
- At least 4 GiB of Linux-visible RAM (`MemTotal >= 4,194,304 KiB`).
- At least 20 GiB free on the filesystem containing the checkout.
- An administrator account with `sudo`.

The current checkout is not a supported build host on macOS or x86_64. In a VM, check the guest's `/proc/meminfo`; the VM's configured memory is not necessarily the memory visible to Linux.

## 2. Prepare and validate

From the project root:

```sh
sudo ./scripts/install-build-dependencies.sh
./scripts/dependency-check.sh
./scripts/validate-prebuild.sh
```

The dependency installer installs only missing host packages from Debian repositories. It can update APT indexes and install packages, so review its output. It does not install those packages into the target image.

The pre-build validator checks the host and architecture, target package candidates and APT simulation, build configuration, shell syntax and modes, desktop/branding inputs, staged developer manager, and generated UEFI/SquashFS settings. It does not call `lb build` or generate an ISO. Validation logs are written under `logs/`; set `KERNELX_VALIDATION_LOG` and `KERNELX_APT_SIMULATION_LOG` to choose alternate paths.

The build wrapper repeats staging and validation before generating. Running `build/prepare-build.sh` is optional preparation only; it does not produce an ISO.

## 3. Generate the ISO

Review the source changes, available disk space, current build state, and any existing release artifact. Then run the explicit generation command from the project root:

```sh
sudo ./build/build-iso.sh --generate
```

This runs live-build and can take significant time and disk space. The wrapper writes a timestamped log under `logs/`, preserves stale stage markers rather than deleting them, and keeps build caches and working directories. Do not run `lb clean` or remove `chroot/`, `binary/`, `cache/`, or `.build/` as a routine recovery step; diagnose the log first.

Expected output:

```text
output/KernelX-OS-1.0.0-arm64.iso
output/KernelX-OS-1.0.0-arm64.iso.sha256
```

The `output/` directory is created as needed. If an ISO and checksum already exist, the wrapper checks that they form a valid pair, verifies the checksum and EFI boot metadata, and archives them under `output/archive/` before rebuilding. An incomplete pair, failed verification, or a root-level `live-image-arm64.iso` collision stops the process. Do not manually delete an existing artifact to bypass these safeguards.

## 4. Verify build artifacts

Run both checks after the build:

```sh
./build/verify-checksum.sh \
  output/KernelX-OS-1.0.0-arm64.iso \
  output/KernelX-OS-1.0.0-arm64.iso.sha256
./build/validate-iso.sh output/KernelX-OS-1.0.0-arm64.iso
```

The checksum check confirms the ISO matches its sidecar. The ISO validator inspects system-area/El Torito metadata for EFI boot information. Neither proves successful ARM64 firmware boot, a working desktop, or a functioning installer.

## 5. Release acceptance

Before calling an image a release, complete [the release checklist](release-checklist.md), including:

1. Boot normal and fail-safe live entries on ARM64 UEFI hardware or UTM on Apple Silicon.
2. Confirm live login, desktop, Firefox ESR, networking, audio, file manager, power integration, branding, and `kernelx-dev`.
3. Test the installer on a disposable virtual disk; confirm account creation, partition selection, installation, first boot, and branding. Never use a disk with valuable data for installer testing.
4. Test persistence only with disposable media configured for Debian Live persistence; the boot option alone does not provide persistent storage.
5. Record the ISO size, checksum, machine/VM configuration, boot results, installer results, and measured idle resource use in the release evidence.
6. Update `docs/release-notes.md` and `BUILD_STATUS.md` with tested results and known limitations. Do not mark untested behavior as verified.

Only publish the ISO and its checksum after these gates pass. Keep the matching checksum file beside the ISO when distributing it.

## Recovery and failure handling

Read [Troubleshooting](troubleshooting.md) and the timestamped build log first. The wrapper contains narrow recovery for known stale live-build markers; it does not guarantee every interrupted build can resume. Preserve caches, working directories, markers, and prior artifacts until the failure is understood. If the wrapper stops because the old release cannot be verified, investigate the image/checksum pair rather than bypassing verification.

The XZ SquashFS configuration intentionally leaves the generic compression-level setting empty. Debian 13's mksquashfs does not support passing its generic compression-level option for XZ; do not add one without checking the installed tool's supported XZ options.
