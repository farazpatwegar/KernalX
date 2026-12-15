#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
log="$ROOT_DIR/logs/branding-$(date +%Y%m%d-%H%M%S).log"
mkdir -p "$ROOT_DIR/logs" "$ROOT_DIR/config/includes.chroot/usr/share/backgrounds" "$ROOT_DIR/config/includes.chroot/usr/share/icons/hicolor/512x512/apps" "$ROOT_DIR/config/includes.chroot/usr/share/icons/hicolor/scalable/apps" "$ROOT_DIR/config/includes.chroot/usr/share/plymouth/themes/kernelx"
exec > >(tee -a "$log") 2>&1
install -m 0644 "$ROOT_DIR/branding/assets/kernelx-mark.png" "$ROOT_DIR/config/includes.chroot/usr/share/icons/hicolor/512x512/apps/kernelx.png"
install -m 0644 "$ROOT_DIR/branding/assets/kernelx-mark.svg" "$ROOT_DIR/config/includes.chroot/usr/share/icons/hicolor/scalable/apps/kernelx.svg"
install -m 0644 "$ROOT_DIR/branding/assets/kernelx-nord-wallpaper.png" "$ROOT_DIR/config/includes.chroot/usr/share/backgrounds/kernelx-nord.png"
install -m 0644 "$ROOT_DIR/branding/assets/kernelx-nord-wallpaper.png" "$ROOT_DIR/config/bootloaders/grub-pc/splash.png"
install -m 0644 "$ROOT_DIR/branding/assets/kernelx-mark.png" "$ROOT_DIR/config/includes.chroot/usr/share/plymouth/themes/kernelx/kernelx-mark.png"
for f in "$ROOT_DIR/branding/assets/kernelx-mark.svg" "$ROOT_DIR/branding/assets/kernelx-wordmark.svg"; do test -s "$f"; done
for f in "$ROOT_DIR/config/bootloaders/grub-pc/splash.svg" "$ROOT_DIR/config/includes.chroot/usr/share/plymouth/themes/kernelx/kernelx.plymouth" "$ROOT_DIR/config/includes.chroot/usr/share/plymouth/themes/kernelx/kernelx.script"; do test -s "$f"; done
echo 'KernelX artwork staged for desktop, LightDM, GRUB splash, and Plymouth.'
echo "Log: $log"
