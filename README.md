# KernelX OS

KernelX OS 1.0.0 is a Debian 13 Trixie ARM64 desktop for UEFI systems and Apple Silicon virtual machines. It uses Xfce 4.20 on X11 with KernelX Nord branding and a guided disk installer. Firefox ESR and Microsoft Visual Studio Code are included in the default desktop; larger language toolchains remain optional through `kernelx-dev`.

The previously generated ISO is archived. The updated installer and login fixes have passed non-generating validation but still require a fresh build and boot test. See [BUILD_STATUS.md](BUILD_STATUS.md) for current build status and logs.

## Target profile

- Debian 13 Trixie, ARM64, UEFI GRUB
- Live session account `kernelx` (password `live` if prompted); LightDM Xfce autologin
- Graphical Debian Installer live mode for guided disk installation and user account creation
- Xfce, Thunar/GVfs, NetworkManager, PipeWire
- Firefox ESR and Visual Studio Code for everyday browsing and coding
- Nord Dark styling, Papirus icons, JetBrains Mono, Plank
- SquashFS with XZ compression and mksquashfs-supported default settings
- Optional language and build environments via `kernelx-dev`; VS Code is the preinstalled editor
- Debian remains the package base; KernelX branding is applied to the boot menu, live desktop, login screen, splash screen, and system identity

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
