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
cd "$ROOT_DIR"
"$ROOT_DIR/scripts/stage-dev-manager.sh"
"$ROOT_DIR/scripts/apply-branding.sh"
"$ROOT_DIR/scripts/select-target.sh"
"$ROOT_DIR/scripts/validate-prebuild.sh"
free_kb="$(df -Pk "$ROOT_DIR" | awk 'NR==2 {print $4}')"
(( free_kb >= 20 * 1024 * 1024 )) || { echo 'At least 20 GiB free space is required.' >&2; exit 1; }
ram_kb="$(awk '/MemTotal:/ {print $2}' /proc/meminfo)"
# MemTotal is reported in KiB; this is a 4 GiB Linux-visible threshold, not 4 decimal GB.
(( ram_kb >= 4 * 1024 * 1024 )) || { echo 'At least 4 GiB of Linux-visible RAM (MemTotal) is required; increase the VM allocation and recheck /proc/meminfo before generation.' >&2; exit 1; }
ARCH="$(dpkg --print-architecture)"
release="$ROOT_DIR/output/KernelX-OS-1.0.0-$ARCH.iso"
# live-build names hybrid (amd64) images differently.
live_iso="$ROOT_DIR/live-image-$ARCH.iso"
[[ "$ARCH" != amd64 ]] || live_iso="$ROOT_DIR/live-image-$ARCH.hybrid.iso"
checksum="${release}.sha256"
mkdir -p "$ROOT_DIR/output"
[[ ! -e "$live_iso" ]] || { echo 'Refusing to overwrite a pre-existing live image in the project root.' >&2; exit 1; }
if [[ -e "$release" || -e "$checksum" ]]; then
  [[ -f "$release" && -f "$checksum" ]] || {
    echo "An ISO/checksum pair is incomplete; refusing to archive or overwrite it: $release" >&2
    exit 1
  }
  "$ROOT_DIR/build/verify-checksum.sh" "$release" "$checksum"
  "$ROOT_DIR/build/validate-iso.sh" "$release"
  "$ROOT_DIR/build/create-checksum.sh" "$release"
  archive_root="$ROOT_DIR/output/archive"
  archive_dir="$archive_root/$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$archive_root"
  [[ ! -e "$archive_dir" ]] || { echo "Archive destination already exists: $archive_dir" >&2; exit 1; }
  mkdir -- "$archive_dir"
  mv -- "$release" "$checksum" "$archive_dir/"
  "$ROOT_DIR/build/verify-checksum.sh" "$archive_dir/$(basename -- "$release")" "$archive_dir/$(basename -- "$checksum")"
  echo "Archived verified previous release: $archive_dir"
fi
log_file="$ROOT_DIR/logs/build-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$log_file") 2>&1
./auto/config
# A resumed build can also have completed chroot markers but no installed
# kernel. In that case the old rootfs was incomplete; archive chroot, installer,
# and binary stage markers so live-build reinstalls the target and rebuilds it.
. "$ROOT_DIR/config/binary"
. "$ROOT_DIR/config/chroot"
# If a live installer has just been enabled but its binary payload is absent,
# preserve any stale installer markers so live-build retrieves the installer.
if [[ "${LB_DEBIAN_INSTALLER:-none}" != none && ! -d "$ROOT_DIR/binary/install" ]]; then
  for stage_marker in "$ROOT_DIR"/.build/installer_*; do
    [[ -f "$stage_marker" ]] || continue
    stale_stage_marker="${stage_marker}.stale-missing-installer-$(date +%Y%m%d-%H%M%S)-$$"
    [[ ! -e "$stale_stage_marker" ]] || { echo "Refusing to overwrite stale installer marker archive: $stale_stage_marker" >&2; exit 1; }
    mv -- "$stage_marker" "$stale_stage_marker"
    echo "Archived stale installer stage marker: $stale_stage_marker"
  done
fi
# Refresh generated GRUB data when it lacks the shared live account or the
# newly configured installer entry. The EFI image and internal checksums embed
# that data, so archive their markers too and let live-build regenerate them.
grub_cfg="$ROOT_DIR/binary/boot/grub/grub.cfg"
grub_cfg_marker="$ROOT_DIR/.build/binary_grub_cfg"
failsafe_line=''
if [[ -f "$grub_cfg" ]]; then
  failsafe_line="$(awk '/fail-safe mode/ { getline; print; exit }' "$grub_cfg")"
fi
grub_cfg_stale=false
[[ "$failsafe_line" == *username=kernelx* ]] || grub_cfg_stale=true
if [[ "${LB_DEBIAN_INSTALLER:-none}" != none && ! -f "$ROOT_DIR/binary/boot/grub/install.cfg" ]]; then
  grub_cfg_stale=true
fi
if [[ -f "$grub_cfg_marker" && "$grub_cfg_stale" == true ]]; then
  for stage_name in binary_grub_cfg binary_grub-efi binary_checksums; do
    stage_marker="$ROOT_DIR/.build/$stage_name"
    [[ -f "$stage_marker" ]] || continue
    stale_stage_marker="${stage_marker}.stale-grub-config-$(date +%Y%m%d-%H%M%S)-$$"
    [[ ! -e "$stale_stage_marker" ]] || { echo "Refusing to overwrite stale GRUB marker archive: $stale_stage_marker" >&2; exit 1; }
    mv -- "$stage_marker" "$stale_stage_marker"
    echo "Archived stale GRUB stage marker: $stale_stage_marker"
  done
fi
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
# The wrapper moves a completed ISO into output/. If a later run is attempted,
# live-build's binary_iso marker may remain while its root-level output is gone.
# Preserve that stale marker and let live-build recreate the ISO from binary/.
binary_iso_marker="$ROOT_DIR/.build/binary_iso"
if [[ -f "$binary_iso_marker" && ! -f "$live_iso" ]]; then
  stale_iso_marker="$binary_iso_marker.stale-missing-iso-$(date +%Y%m%d-%H%M%S)-$$"
  [[ ! -e "$stale_iso_marker" ]] || { echo "Refusing to overwrite stale ISO marker archive: $stale_iso_marker" >&2; exit 1; }
  mv -- "$binary_iso_marker" "$stale_iso_marker"
  echo "Archived stale binary_iso stage marker: $stale_iso_marker"
fi
# A failed live-build run can leave a self-referencing trixie link beneath
# the testing alias; preserve that single invalid link outside binary/.
testing_dists="$ROOT_DIR/binary/dists/testing"
nested_trixie_link="$testing_dists/trixie"
if [[ -L "$testing_dists" && "$(readlink -- "$testing_dists")" == trixie &&
      -L "$nested_trixie_link" && "$(readlink -- "$nested_trixie_link")" == trixie ]]; then
  [[ -d "$ROOT_DIR/.build" ]] || { echo 'Cannot archive stale trixie link: .build is missing.' >&2; exit 1; }
  stale_trixie_link="$ROOT_DIR/.build/binary-dists-trixie-self-link-$(date +%Y%m%d-%H%M%S)-$$"
  [[ ! -e "$stale_trixie_link" && ! -L "$stale_trixie_link" ]] || {
    echo "Refusing to overwrite stale link archive: $stale_trixie_link" >&2
    exit 1
  }
  mv -- "$nested_trixie_link" "$stale_trixie_link"
  echo "Archived stale self-referencing distribution link: $stale_trixie_link"
fi
lb build
artifact="$live_iso"
[[ -f "$artifact" ]] || { echo "live-build completed but expected output missing: $artifact" >&2; exit 1; }
mv -- "$artifact" "$release"
"$ROOT_DIR/build/create-checksum.sh" "$release"
echo "ISO generated: $release"
