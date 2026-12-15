#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$ROOT_DIR/logs"
log="$ROOT_DIR/logs/prepare-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$log") 2>&1
printf 'Preparing KernelX inputs (no ISO generation): %s\n' "$(date -Is)"
printf 'Project: %s\n' "$ROOT_DIR"
printf 'Architecture: '; dpkg --print-architecture
printf 'Free disk: '; df -h "$ROOT_DIR" | awk 'NR==2 {print $4 " available on " $6}'
printf 'Network DNS: '; getent hosts deb.debian.org >/dev/null 2>&1 && echo reachable || echo unavailable
"$ROOT_DIR/scripts/dependency-check.sh"
"$ROOT_DIR/scripts/stage-dev-manager.sh"
"$ROOT_DIR/scripts/apply-branding.sh"
"$ROOT_DIR/scripts/configure-desktop.sh"
echo "Prepared inputs only. Log: $log"
