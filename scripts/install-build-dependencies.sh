#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="$ROOT_DIR/logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/dependency-install-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$LOG_FILE") 2>&1
packages=(live-build debootstrap xorriso squashfs-tools grub-common dosfstools mtools rsync build-essential git curl ca-certificates ripgrep)
case "$(dpkg --print-architecture)" in
  arm64) packages+=(grub-efi-arm64-bin) ;;
  amd64) packages+=(grub-efi-amd64-bin grub-pc-bin) ;;
  *) echo 'Build host must be ARM64 or AMD64.' >&2; exit 1 ;;
esac
if [ "$EUID" -eq 0 ]; then APT=(apt-get); elif command -v sudo >/dev/null 2>&1; then APT=(sudo apt-get); else echo 'Need root or sudo. Run from an administrator account.' >&2; exit 1; fi
missing=()
for package in "${packages[@]}"; do
  status=$(dpkg-query -W -f='${db:Status-Abbrev}' "$package" 2>/dev/null || true)
  [[ "$status" == ii* ]] || missing+=("$package")
done
if ((${#missing[@]} == 0)); then echo 'All build dependencies are already installed.'; exit 0; fi
echo "Missing packages: ${missing[*]}"
"${APT[@]}" update
"${APT[@]}" install --no-install-recommends "${missing[@]}"
for package in "${missing[@]}"; do dpkg-query -W -f='${binary:Package} ${Version} ${db:Status-Abbrev}\n' "$package"; done
echo "Install log: $LOG_FILE"
