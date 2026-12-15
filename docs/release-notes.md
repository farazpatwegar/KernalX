# KernelX OS 1.0.0 — release preparation notes

KernelX OS 1.0.0 is prepared as a minimal Debian 13 Trixie ARM64 live desktop. The planned desktop is Xfce 4.20 on X11 with LightDM, Nord Dark colors, Papirus icons, JetBrains Mono, and Plank. Users opt into development stacks through `kernelx-dev`; they are absent from the automatic ISO package lists.

The live-build configuration selects ARM64, UEFI GRUB, a live account, NetworkManager, persistence readiness, and an XZ-compressed SquashFS root filesystem. The distribution currently has no disk installer configuration. No ISO exists yet, so this is a pre-build release candidate configuration, not a boot-tested release. See the validation report and release checklist for exact outstanding gates.
