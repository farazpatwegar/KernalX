# Installation and first use

## Live session

The prepared release is intended to boot on ARM64 UEFI systems (including Apple Silicon virtual machines). Select the KernelX live entry in GRUB. The configured live account is `kernelx`; LightDM is configured for a live-session autologin and the desktop should start with the Nord theme. The planned release is live-only: no compatible disk installer has been configured or validated yet.

Networking uses NetworkManager; connect through the panel applet. Audio uses PipeWire and the Xfce PulseAudio-compatible panel plugin. Thunar provides file management. Plank starts for each new live user through the Xfce skeleton configuration. Power management follows Xfce defaults.

Persistence is readiness-configured. A separate writable persistence volume must contain the Debian Live persistence label and a suitable `persistence.conf`; without it, live changes are temporary. Exact UTM device setup remains to be tested against a booted image.

## Optional development tools

Use `kernelx-dev` to install individual environments after boot. For example, `kernelx-dev install python`; the manager checks compatibility and asks before making package changes. See [Developer Manager](developer-manager.md) and [Optional Environments](optional-environments.md).
