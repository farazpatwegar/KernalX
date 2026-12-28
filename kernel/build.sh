#!/usr/bin/env bash
# Build KernelX kernel .deb packages on Debian 13 (ARM64 or AMD64).
# Output: kernel/out/*.deb
set -Eeuo pipefail
here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
case "$(dpkg --print-architecture)" in arm64|amd64) ;; *) echo 'Build host must be ARM64 or AMD64.' >&2; exit 1 ;; esac

sudo apt-get update
sudo apt-get install -y build-essential bc bison flex libssl-dev libelf-dev \
  libdw-dev dwarves debhelper rsync cpio kmod xz-utils zstd python3 linux-source

work="${KERNELX_WORK:-$HOME/kbuild}"
free_kb="$(df -Pk "$HOME" | awk 'NR==2 {print $4}')"
(( free_kb >= 35 * 1024 * 1024 )) || { echo 'Need at least 35 GiB free.' >&2; exit 1; }

tarball="$(ls /usr/src/linux-source-*.tar.xz | sort -V | tail -n1)"
src="$work/$(basename "$tarball" .tar.xz)"
rm -rf "$work"
mkdir -p "$work" "$here/out"
tar -xf "$tarball" -C "$work"

base="${KERNEL_BASE_CONFIG:-/boot/config-$(uname -r)}"
"$here/apply.sh" "$src"
"$here/configure.sh" "$src" "$base"
make -C "$src" -j"${JOBS:-$(nproc)}" bindeb-pkg

rm -f "$here"/out/*.deb
cp "$work"/linux-image-*.deb "$work"/linux-headers-*.deb "$here/out/"
echo "Packages are in $here/out"
