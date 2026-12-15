# KernelX OS

KernelX OS 1.0.0 is a Debian 13 Trixie ARM64 live desktop configuration designed for UEFI systems and Apple Silicon virtual machines. Its base image uses Xfce 4.20 on X11 and a curated Nord Dark desktop. Optional development environments are installed after boot through `kernelx-dev`.

The ISO has **not** been generated or boot-tested. The latest non-generating validation passes, including ARM64 package checks, clean APT simulation, and isolated live-build configuration. Host DNS and Debian HTTPS work outside the network-isolated sandbox. The guest currently exposes 3.82 GiB RAM, below the build script's 4 GiB `MemTotal` threshold; see [BUILD_STATUS.md](BUILD_STATUS.md) for the UTM setting analysis. ISO generation remains gated on that resource requirement and explicit approval.

## Target profile

- Debian 13 Trixie, ARM64, UEFI GRUB
- Live user `kernelx`, LightDM Xfce session
- Xfce, Thunar/GVfs, NetworkManager, PipeWire
- Nord Dark styling, Papirus icons, JetBrains Mono, Plank
- SquashFS with XZ compression and mksquashfs-supported default settings
- Optional developer profiles via `kernelx-dev`; no language toolchains in the base package lists
- Live-only configuration; no disk installer is enabled pending compatibility validation

## Project layout

- `auto/config`, `config/` — reproducible live-build inputs
- `config/package-lists/build-host.list` — build-host dependencies, excluded from target package lists
- `config/dev-profiles/`, `scripts/dev/` — optional environments and manager source
- `branding/` — original KernelX logo and wallpaper assets
- `scripts/` — staging, validation, dependency and resource helpers
- `build/` — gated ISO build and verification/checksum entry points
- `docs/` — design, use, troubleshooting, validation and release records
- `logs/` — preserved audit and operation logs
- `output/` — reserved for release artifacts

See [BUILD_STATUS.md](BUILD_STATUS.md), [TODO.md](TODO.md), and [the release checklist](docs/release-checklist.md). Run `./scripts/validate-prebuild.sh` for non-generating checks. After explicit approval, ISO generation uses `sudo ./build/build-iso.sh --generate`.
