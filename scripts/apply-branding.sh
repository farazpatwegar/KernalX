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
if [[ "$EUID" -eq 0 || -w "$ROOT_DIR/config/includes.installer" ]]; then
  mkdir -p "$ROOT_DIR/config/includes.installer/usr/share/graphics"
  for logo in logo_debian.png logo_debian_dark.png logo_installer.png logo_installer_dark.png; do
    install -m 0644 "$ROOT_DIR/branding/assets/kernelx-installer-banner.png" "$ROOT_DIR/config/includes.installer/usr/share/graphics/$logo"
  done
else
  echo 'Installer logo staging skipped: config/includes.installer is root-owned; the guarded build wrapper stages it before validation.'
fi
if [[ "$EUID" -eq 0 || -w "$ROOT_DIR/config/archives" ]]; then
  for file in microsoft-code.key microsoft-code.list; do
    source="$ROOT_DIR/config/vendor/$file"
    target="$ROOT_DIR/config/archives/$file"
    if [[ -e "$target" ]]; then
      cmp -s "$source" "$target" || { echo "Refusing to overwrite different existing archive configuration: $target" >&2; exit 1; }
    else
      install -m 0644 "$source" "$target"
    fi
  done
else
  echo 'VS Code APT source staging skipped: config/archives is root-owned; the guarded build wrapper stages it before validation.'
fi
for f in "$ROOT_DIR/branding/assets/kernelx-mark.svg" "$ROOT_DIR/branding/assets/kernelx-wordmark.svg"; do test -s "$f"; done
for f in "$ROOT_DIR/branding/assets/kernelx-installer-banner.svg" "$ROOT_DIR/branding/assets/kernelx-installer-banner.png"; do test -s "$f"; done
for f in "$ROOT_DIR/config/bootloaders/grub-pc/splash.svg" "$ROOT_DIR/config/includes.chroot/usr/share/plymouth/themes/kernelx/kernelx.plymouth" "$ROOT_DIR/config/includes.chroot/usr/share/plymouth/themes/kernelx/kernelx.script"; do test -s "$f"; done
echo 'KernelX artwork staged for desktop, LightDM, GRUB, Debian Installer, and Plymouth.'
echo "Log: $log"
