#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$ROOT_DIR/logs"
log="$ROOT_DIR/logs/performance-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$log") 2>&1
printf 'KernelX resource snapshot: %s\n' "$(date -Is)"
printf 'Architecture: '; dpkg --print-architecture
printf 'CPU threads: '; getconf _NPROCESSORS_ONLN
awk '/MemTotal|MemAvailable|SwapTotal/ {print}' /proc/meminfo
printf 'Disk: '; df -hP "$ROOT_DIR" | awk 'NR==2 {print $4 " free (" $5 " used)"}'
printf '\nTarget design constraints:\n- Curated Xfce packages; xfce4-goodies excluded.\n- Developer toolchains are absent from automatic ISO lists.\n- Plymouth and NetworkManager use packaged services; no extra daemon suite is enabled.\n- SquashFS uses XZ with mksquashfs-supported default settings.\n- No system services were disabled by this report.\n'
printf 'Log: %s\n' "$log"
