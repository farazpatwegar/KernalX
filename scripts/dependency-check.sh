#!/usr/bin/env bash
set -euo pipefail
packages=(live-build debootstrap xorriso squashfs-tools "grub-efi-$(dpkg --print-architecture)-bin" grub-common dosfstools mtools rsync build-essential git curl ca-certificates ripgrep)
printf 'Host architecture: '; dpkg --print-architecture
for package in "${packages[@]}"; do
  if dpkg-query -W -f='${db:Status-Abbrev}' "$package" 2>/dev/null | grep -q '^ii'; then
    printf 'installed\t%s\n' "$package"
  else printf 'missing\t%s\n' "$package"; fi
done
if ! getent hosts deb.debian.org >/dev/null 2>&1; then echo 'Network check failed: deb.debian.org does not resolve.' >&2; exit 2; fi
