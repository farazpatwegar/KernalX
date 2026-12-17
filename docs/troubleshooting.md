# Troubleshooting

## Pre-build validation

Run `./scripts/validate-prebuild.sh` and inspect `logs/prebuild-validation.log` and `logs/apt-target-simulation.log`. Package candidate failures usually mean the local Trixie package index is stale or the package is unavailable for ARM64. Refresh package indexes on the build host through the normal approved package-management process, then rerun validation.

## Build prerequisites

The build script requires a Debian 13 ARM64 host, working Debian mirror access, 20 GiB free space, and `MemTotal` of at least 4,194,304 KiB (4 GiB visible to Linux). UTM's configured memory is not identical to guest `MemTotal`; verify `/proc/meminfo` after changing guest memory. Before rebuilding, it verifies the checksum and UEFI metadata of an existing release ISO and archives its ISO/checksum pair under `output/archive/`. If the checksum is missing or invalid, or a root-level `live-image-arm64.iso` already exists, it stops without archiving the release. Preserve any build work tree and logs when diagnosing errors.

If a build reports both a TLS failure for `packages.microsoft.com` and `Unable to locate package code`, it is using stale VS Code package/repository configuration. VS Code is not part of the current base image. Synchronize the current project sources on the Debian build host, then run `scripts/apply-branding.sh` and `scripts/validate-prebuild.sh`; validation rejects stale `code` package entries and Microsoft repository sources. Do not disable TLS certificate checks or use `trusted=yes`. Keep the existing `chroot/`, `cache/`, and `.build/` state; do not run `lb clean` to fix this package-list mismatch.

If live-build reports `ln: failed to create symbolic link 'binary/dists/testing/trixie': File exists`, inspect that exact path with `ls -ld` and `readlink`. The build wrapper archives the specific stale self-referencing `trixie` link when its target and parent alias match; it does not remove the distribution tree or other build state. If the link has a different target or type, stop and investigate rather than cleaning `binary/` or running `lb clean`.

## Live session

The live account is `kernelx`; LightDM is configured for automatic session startup. If the greeter appears, select the Xfce session. NetworkManager is exposed through the panel network applet. Audio uses PipeWire with the Xfce volume plugin. If icons or wallpaper appear missing, check package installation and the staged paths in `config/includes.chroot/usr/share/`.

Persistence requires a separate writable persistence medium and a valid `persistence.conf`. It is not available merely by enabling the `persistence` boot parameter.

## Developer environments

Use `kernelx-dev status` to inspect installed profiles. Failed profile checks include missing Debian package candidates, architecture incompatibility, network/DNS failures, insufficient space, or an APT transaction that would remove existing packages. Review the per-user logs under `~/.local/state/kernelx/logs/` (or `/var/log/kernelx/` when writable). APT package state is not changed during `--dry-run`.

No booted ISO is available yet; runtime troubleshooting remains pending the approved build and UTM/hardware test.
