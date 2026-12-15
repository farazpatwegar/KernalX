#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ "${1:-}" != --generate || $# -ne 1 ]]; then
  echo 'ISO generation is gated. After explicit project approval, run:'
  echo '  sudo ./build/build-iso.sh --generate'
  echo 'This invocation did not configure or generate an ISO.'
  exit 2
fi
[[ "$EUID" -eq 0 ]] || { echo 'Run the approved build command through sudo.' >&2; exit 1; }
"$ROOT_DIR/scripts/validate-prebuild.sh"
free_kb="$(df -Pk "$ROOT_DIR" | awk 'NR==2 {print $4}')"
(( free_kb >= 20 * 1024 * 1024 )) || { echo 'At least 20 GiB free space is required.' >&2; exit 1; }
ram_kb="$(awk '/MemTotal:/ {print $2}' /proc/meminfo)"
# MemTotal is reported in KiB; this is a 4 GiB Linux-visible threshold, not 4 decimal GB.
(( ram_kb >= 4 * 1024 * 1024 )) || { echo 'At least 4 GiB of Linux-visible RAM (MemTotal) is required; increase the VM allocation and recheck /proc/meminfo before generation.' >&2; exit 1; }
release="$ROOT_DIR/output/KernelX-OS-1.0.0-arm64.iso"
[[ ! -e "$release" ]] || { echo "Refusing to overwrite existing artifact: $release" >&2; exit 1; }
[[ ! -e "$ROOT_DIR/live-image-arm64.iso" ]] || { echo 'Refusing to overwrite a pre-existing live-image-arm64.iso in the project root.' >&2; exit 1; }
log_file="$ROOT_DIR/logs/build-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$log_file") 2>&1
cd "$ROOT_DIR"
./auto/config
lb build
artifact="$ROOT_DIR/live-image-arm64.iso"
[[ -f "$artifact" ]] || { echo "live-build completed but expected output missing: $artifact" >&2; exit 1; }
mv -- "$artifact" "$release"
"$ROOT_DIR/build/create-checksum.sh" "$release"
echo "ISO generated: $release"
