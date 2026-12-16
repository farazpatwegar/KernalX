# Installation and first use

## Live session

The prepared release targets ARM64 UEFI systems, including Apple Silicon virtual machines. In GRUB, choose **Live system (arm64)** for the desktop. The live account is `kernelx` with the Debian Live default password `live` if a prompt appears; LightDM is configured to log this account in automatically. The fail-safe entry now uses the same account.

To install KernelX OS to a disk, choose **KernelX OS graphical installer** (or **Install KernelX OS**) in GRUB. Follow the installer prompts to select language, region, keyboard, disk layout, and create your own account and password. Review the selected target disk carefully before confirming partitioning; installation writes to that disk. The installer copies the live system to the target. The ARM64 installer has been enabled in the build configuration; its complete install flow still needs a UTM or hardware acceptance test before release.

Networking uses NetworkManager; connect through the panel applet. Audio uses PipeWire and the Xfce PulseAudio-compatible panel plugin. Thunar provides file management. Plank starts for each new live user through the Xfce skeleton configuration. Power management follows Xfce defaults.

Firefox ESR is the default web browser and is available from the desktop application menu.

Persistence is readiness-configured. A separate writable persistence volume must contain the Debian Live persistence label and a suitable `persistence.conf`; without it, live changes are temporary. Exact UTM device setup remains to be tested against a booted image.

## Optional development tools

Use `kernelx-dev` to install individual environments after boot. For example, `kernelx-dev install python`; the manager checks compatibility and asks before making package changes. See [Developer Manager](developer-manager.md) and [Optional Environments](optional-environments.md).
