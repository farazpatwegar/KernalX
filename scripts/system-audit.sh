#!/usr/bin/env bash
set -uo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_FILE="$ROOT_DIR/logs/system-audit.log"
mkdir -p "$ROOT_DIR/logs"
{
  printf '\n===== KernelX system audit: %s =====\n' "$(date -Is)"
  printf '\n-- OS --\n'; cat /etc/os-release 2>&1
  printf '\n-- Kernel and architecture --\n'; uname -a 2>&1; dpkg --print-architecture 2>&1
  printf '\n-- CPU --\n'; nproc 2>&1
  printf '\n-- Memory and swap --\n'; free -h 2>&1
  printf '\n-- Filesystems --\n'; df -hT / "$ROOT_DIR" 2>&1
  printf '\n-- User and sudo --\n'; id 2>&1
  if command -v sudo >/dev/null 2>&1; then
    if sudo -n -v >/dev/null 2>&1; then echo 'sudo: non-interactive access available'; else echo 'sudo: no non-interactive access'; fi
  else echo 'sudo: not installed'; fi
  printf '\n-- Network/DNS --\n'
  if getent hosts deb.debian.org; then echo 'DNS: resolution succeeded'; else echo 'DNS: resolution failed'; fi
  if command -v curl >/dev/null 2>&1; then curl -I --max-time 8 https://deb.debian.org/ 2>&1 | head -12; else echo 'curl unavailable'; fi
  printf '\n-- APT sources --\n'
  for f in /etc/apt/sources.list /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/*.sources; do
    [ -f "$f" ] || continue; echo "### $f"; cat "$f"
  done
  printf '\n-- Relevant package state --\n'
  dpkg-query -W -f='${binary:Package}\t${Version}\t${db:Status-Abbrev}\n' live-build debootstrap xorriso squashfs-tools grub-efi-arm64-bin grub-common dosfstools mtools rsync build-essential git curl ca-certificates 2>&1 || true
  printf '\n-- Relevant commands --\n'
  for cmd in lb debootstrap xorriso mksquashfs grub-mkstandalone rsync git curl codex; do printf '%s: ' "$cmd"; command -v "$cmd" || true; done
  printf '\n-- Project files --\n'
  find "$ROOT_DIR" -maxdepth 5 -type f -not -path "$ROOT_DIR/.git/*" -not -path "$ROOT_DIR/output/*" -not -path "$ROOT_DIR/logs/*" -printf '%P\t%s bytes\n' | sort
  printf '\n===== End audit =====\n'
} 2>&1 | tee -a "$LOG_FILE"
