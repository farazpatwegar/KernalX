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
# A resumed build can also have completed chroot markers but no installed
# kernel. In that case the old rootfs was incomplete; archive chroot, installer,
# and binary stage markers so live-build reinstalls the target and rebuilds it.
. "$ROOT_DIR/config/binary"
. "$ROOT_DIR/config/chroot"
if [[ "${LB_BUILD_WITH_CHROOT:-false}" == true && "${LB_LINUX_PACKAGES:-none}" != none && -f "$ROOT_DIR/.build/chroot_linux-image" ]]; then
  kernel_found=false
  for kernel in "$ROOT_DIR"/chroot/boot/vmlinuz-* "$ROOT_DIR"/chroot/chroot/boot/vmlinuz-*; do
    if [[ -e "$kernel" ]]; then kernel_found=true; break; fi
  done
  if [[ "$kernel_found" == false ]]; then
    stale_suffix="stale-incomplete-kernel-$(date +%Y%m%d-%H%M%S)-$$"
    for stage_marker in "$ROOT_DIR"/.build/chroot_* "$ROOT_DIR"/.build/installer_* "$ROOT_DIR"/.build/binary_*; do
      [[ -f "$stage_marker" ]] || continue
      [[ "$stage_marker" != *.stale-* ]] || continue
      stale_stage_marker="${stage_marker}.${stale_suffix}"
      [[ ! -e "$stale_stage_marker" ]] || { echo "Refusing to overwrite stale stage archive: $stale_stage_marker" >&2; exit 1; }
      mv -- "$stage_marker" "$stale_stage_marker"
      echo "Archived incomplete build stage marker: $stale_stage_marker"
    done
    if [[ -d "$ROOT_DIR/cache/binary_rootfs" ]]; then
      stale_rootfs_cache="$ROOT_DIR/cache/binary_rootfs.${stale_suffix}"
      [[ ! -e "$stale_rootfs_cache" ]] || { echo "Refusing to overwrite stale rootfs cache archive: $stale_rootfs_cache" >&2; exit 1; }
      mv -- "$ROOT_DIR/cache/binary_rootfs" "$stale_rootfs_cache"
      echo "Archived rootfs cache without a kernel: $stale_rootfs_cache"
    fi
  fi
fi
# A failed build can leave the binary_chroot stage marker without its nested
# chroot output. The installer stage restores the flat layout before binary
# stages, so preserve the stale marker and let live-build recreate that copy.
binary_chroot_marker="$ROOT_DIR/.build/binary_chroot"
nested_chroot="$ROOT_DIR/chroot/chroot"
if [[ -f "$binary_chroot_marker" && ! -d "$nested_chroot" ]]; then
  stale_marker="$binary_chroot_marker.stale-$(date +%Y%m%d-%H%M%S)-$$"
  [[ ! -e "$stale_marker" ]] || { echo "Refusing to overwrite stale marker archive: $stale_marker" >&2; exit 1; }
  mv -- "$binary_chroot_marker" "$stale_marker"
  echo "Archived stale binary_chroot stage marker: $stale_marker"
fi
lb build
artifact="$ROOT_DIR/live-image-arm64.iso"
[[ -f "$artifact" ]] || { echo "live-build completed but expected output missing: $artifact" >&2; exit 1; }
mv -- "$artifact" "$release"
"$ROOT_DIR/build/create-checksum.sh" "$release"
echo "ISO generated: $release"
