# Minimal base OS design

KernelX OS 1.0.0 targets Debian 13 Trixie on ARM64, with Xfce 4.20 on X11, LightDM, and a live session. The target image is split into five layers:

1. **Essential base:** Debian live boot/configuration, NetworkManager, kernel, systemd, and packages pulled by the selected desktop.
2. **Desktop:** Xfce, Thunar/GVfs, LightDM GTK greeter, PipeWire audio, power management, notifications, terminal, Firefox ESR, a Docklike dock, a status bar with Whisker menu and generic monitor, Papirus icons, Inter and JetBrains Mono, the KernelX GTK and window themes, and Plymouth. The `xfce4-goodies` bundle and heavyweight editor are excluded.
3. **Developer manager:** the small `kernelx-dev` CLI and manifest files, staged in `/usr/local` without installing any compiler or SDK.
4. **Optional environments:** one profile per requested language/framework in `config/dev-profiles/`; APT installs only after confirmation.
5. **Optional advanced tools:** editors, GitHub CLI, Podman, pnpm, pipx, and terminal utilities are separate profiles.

The build-host dependency manifest is `build/build-host.deps` and is never consumed as an image package list. `developer.list` and `mobile.list` intentionally remain empty. Firefox ESR is the only browser in the base image. No heavyweight editor, Android SDK, Java toolchain, Node.js, PHP, Python development stack, C/C++ compiler, Docker, Rust, or Go is part of automatic target installation. Optional terminal editors are available through `kernelx-dev`.

The target disables Debian recommends and names required integrations directly. A few runtimes arrive as hard dependencies of desktop packages. In particular, Debian's Xfce session depends on `x11-xserver-utils`, which in turn depends on the `cpp` preprocessor package; no `gcc`, `g++`, or `build-essential` compiler is in the clean target closure. The optional Python development stack and all language toolchains remain excluded. The clean-target APT closure is simulated before a build; compressed image size must be measured from a later live-build run. Avoid adding background services beyond desktop package defaults. NetworkManager and PipeWire are the network and audio providers; no parallel network/audio stack is intentionally selected.

Theme colors are Graphite & Volt (`#0f1115`, `#171b22`, `#e6e9ef`, `#c6f24e`). Configs in `/etc/skel` establish defaults for the generated live user and future installed users. UEFI ARM64 GRUB, Debian Installer live mode, and SquashFS are configured in `auto/config`. The installer prompts for the installed system account and disk setup. Its ARM64 install flow remains unverified until booted from the rebuilt image.
