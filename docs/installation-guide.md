# Installation and first use

> **Release-candidate warning:** The ARM64 installer is enabled in the build configuration, but its complete flow has not yet been acceptance-tested. Use a disposable VM or a backed-up test device, not a disk containing valuable data.

## Live session

The configured image targets ARM64 UEFI systems, including Apple Silicon virtual machines. In GRUB, choose **Live system (arm64)** for the desktop. LightDM is configured to start the `kernelx` Xfce live desktop automatically, so no username or password should be needed. If a login prompt appears, the image may not include the current configuration. The fail-safe entry is configured to use the same live account.

To install KernelX OS to a disk, choose the KernelX graphical installer entry in GRUB. If the installer starts, follow its prompts to select language, region, keyboard, disk layout, and create your own account and password. Use those installer-created credentials on the installed system; the live account is not the installed account. Review the selected target disk carefully before confirming partitioning; installation writes to that disk. The installer is configured, but successful installation and first boot are not yet verified for this release candidate.

Networking uses NetworkManager; connect through the panel applet. Audio uses PipeWire and the Xfce PulseAudio-compatible panel plugin. Thunar provides file management. Plank starts for each new live user through the Xfce skeleton configuration. Power management follows Xfce defaults.

Firefox ESR is the default web browser and is available from the desktop application menu.

Persistence support is enabled in the boot configuration, but this does not create persistent storage by itself. A separate writable persistence volume with the Debian Live persistence label and a suitable `persistence.conf` is required. Changes in a normal live session are temporary without it. Exact UTM device setup remains to be tested against a booted image.

## Optional development tools

Use `kernelx-dev` to install individual environments after boot. For example, `kernelx-dev install python`; the manager checks compatibility and asks before making package changes. See [Developer Manager](developer-manager.md) and [Optional Environments](optional-environments.md).
