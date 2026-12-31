# KernelX OS 1.0.0 — ARM64 release candidate

KernelX OS is a lightweight, developer-friendly Debian desktop for ARM64 UEFI computers and Apple Silicon virtual machines. It aims to provide a usable graphical desktop and browser while keeping language toolchains and heavyweight developer applications opt-in.

![KernelX desktop](docs/images/desktop.png)

![Command palette](docs/images/command-palette.png)

![KernelX Hub environments](docs/images/hub-environments.png)

*Preview rendered from this repo's configuration on Xfce 4.18 in a virtual display, with stock launchers standing in for the docklike dock; verify the final look on the Trixie image.*

## Quick start

On a Debian 13 ARM64 build host:

```sh
git clone https://github.com/farazpatwegar/KernalX.git && cd KernalX
sudo ./build.sh --fresh
```

Then boot the ISO in UTM, or write it to a USB drive:

```sh
sudo ./scripts/write-usb.sh output/KernelX-OS-1.0.0-arm64.iso /dev/sdX
```

> **Release status:** This source tree is a release candidate, not a verified stable release. The current ISO must be built and then tested on ARM64 hardware or UTM before release. In particular, graphical installation, installed-system boot, persistence, and runtime performance are not yet acceptance-tested. Do not install it on a disk containing valuable data.

## Purpose

- Provide a familiar, usable live desktop on Debian 13 Trixie ARM64.
- Keep the base image curated and avoid preinstalling SDKs, compilers, and large editors.
- Offer optional developer environments through the `kernelx-dev` command.
- Make the image build reproducible from checked-in Debian Live Build configuration.

## Features

- **Graphite & Volt** identity: own GTK theme, window decorations, logo, boot artwork and six original wallpapers.
- Developer layout on Xfce/X11: a floating dock on the left and a status bar with workspaces, live CPU/memory/disk/IP, search, tray and clock.
- **Command palette** (`Super+Space`): apps, projects, actions, arithmetic, and `> command` to run in a terminal.
- **KernelX Hub** (`Super+H`): system overview, environments, projects, appearance, firewall, updates, Git identity and SSH key.
- **`kx`** command: `kx info`, `kx new <template> <name>` (Python, Node, web, C, Go, Rust, shell), `kx projects`, `kx env`, `kx wall`.
- HiDPI auto-detection on first login; change any time with `kernelx-display 1|2`.
- Install or remove 20 optional environments from the Hub (`Super+D`).
- Shortcuts: `Super+Space` palette, `Super+A` start menu, `Super+Return` terminal, `Super+E` files, `Super+H` Hub, `Super+D` environments, `Ctrl+Shift+Esc` task manager, `Print` screenshot.
- UTM/QEMU guest tools for screen resizing and shared clipboard.
- Firefox ESR, Thunar, terminal, text editor, image viewer, screenshot tool and task manager.
- NetworkManager for networking and PipeWire for audio.
- KernelX visual identity across the desktop, login, boot menu, and splash configuration.
- Debian Live ARM64 UEFI boot configuration and a `kernelx` live account. LightDM is configured to start the Xfce live desktop automatically without a login prompt.
- Debian Installer live mode is enabled in the build configuration; the ARM64 install flow still needs hands-on verification.
- Lightweight `kernelx-dev` CLI with opt-in profiles for languages, frameworks, and selected tools.
- XZ-compressed SquashFS root filesystem using the installed tool's supported defaults.

The base image uses Debian repositories. Developer profiles check Debian package availability and show the proposed APT changes before installation. Read [Optional development environments](docs/optional-environments.md) for the profile list and limitations.

## Try the live system

Boot the ARM64 UEFI image and select the normal live entry. The live desktop should start automatically; no username or password should be needed. If a login prompt appears, the image may not include the current configuration. After installation, sign in with the username and password created in the installer. Live-session changes are temporary unless persistence is separately configured.

Networking is managed from the desktop panel. Firefox ESR is available from the application menu. To install to disk, select the KernelX graphical installer entry only on a disposable or backed-up target and carefully review its partitioning choices. The install flow has not yet been validated for this release candidate.

## Build from source

Build on a Debian 13 Trixie ARM64 or AMD64 host (physical or virtual), with working Debian mirror access, at least 4 GiB of Linux-visible RAM, and at least 20 GiB free disk space. macOS is not a supported build host. For x86-64 PCs, see [KernelX on a PC](docs/pc.md).

```sh
sudo ./build.sh          # or: sudo ./build.sh --fresh
```

`build.sh` installs missing build dependencies, validates, builds and verifies. Use `--fresh` after changing package lists or `config/includes.chroot`, because live-build skips stages it already completed. It writes the ISO to `output/KernelX-OS-1.0.0-arm64.iso` and a SHA-256 sidecar beside it. Read [Build and release guide](docs/build-instructions.md) before generating, especially if an older image or unfinished live-build state exists.

Verify the image before sharing:

```sh
./build/verify-checksum.sh \
  output/KernelX-OS-1.0.0-arm64.iso \
  output/KernelX-OS-1.0.0-arm64.iso.sha256
./build/validate-iso.sh output/KernelX-OS-1.0.0-arm64.iso
```

These checks do not replace boot, installation, or runtime acceptance tests.

## Documentation

- [Build and release guide](docs/build-instructions.md) — prerequisites, safe build sequence, artifact checks, and release gates.
- [Installation and first use](docs/installation-guide.md) — live session, installer status, and first-boot notes.
- [Developer tools](docs/developer-guide.md) and [Developer Manager reference](docs/developer-manager.md).
- [Optional environments](docs/optional-environments.md) — packages installed by each profile.
- [Troubleshooting](docs/troubleshooting.md).
- [Minimal OS design](docs/minimal-os-design.md) and [architecture](docs/architecture.md).
- [Release checklist](docs/release-checklist.md), [release notes](docs/release-notes.md), and [current build status](BUILD_STATUS.md).

## Project layout

- `auto/config`, `config/` — Debian Live Build configuration and target filesystem inputs.
- `config/dev-profiles/`, `scripts/dev/` — opt-in developer profiles and manager implementation.
- `branding/` — KernelX artwork.
- `scripts/`, `build/` — staging, validation, build, and artifact verification tools.
- `docs/` — user, developer, build, and release documentation.
- `logs/`, `output/` — local build evidence and generated artifacts; not source inputs.

## License and contributions

See [LICENSE](LICENSE) for the project license. Before reporting a build issue, include the Debian release and architecture, the command used, the relevant build-log excerpt, and whether the pre-build validator passed. Remove personal data and credentials from logs before sharing.
