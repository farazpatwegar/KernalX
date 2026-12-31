#!/usr/bin/env bash
# Prepare architecture- and kernel-specific inputs before live-build runs.
set -Eeuo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
arch="$(dpkg --print-architecture)"

pc_list="$root/config/package-lists/pc.list"
rm -f "$pc_list"
[[ "$arch" != amd64 ]] || cp "$root/config/pc-packages.list" "$pc_list"

debs="$root/config/packages.chroot"
rm -f "$debs"/linux-image-*.deb "$debs"/linux-headers-*.deb
if [[ "${KERNELX_KERNEL:-debian}" == custom ]]; then
  compgen -G "$root/kernel/out/linux-image-*-kernelx*_$arch.deb" >/dev/null ||
    { echo "No KernelX kernel for $arch. Run ./kernel/build.sh first." >&2; exit 1; }
  mkdir -p "$debs"
  cp "$root"/kernel/out/linux-image-*_"$arch".deb "$root"/kernel/out/linux-headers-*_"$arch".deb "$debs/"
fi
