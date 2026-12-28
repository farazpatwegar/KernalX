#!/usr/bin/env bash
# Add the KernelX driver to a Linux source tree. Safe to run twice.
# Usage: kernel/apply.sh <linux-source-dir>
set -Eeuo pipefail
here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
src="${1:?usage: apply.sh <linux-source-dir>}"
misc="$src/drivers/misc"
[[ -f "$misc/Kconfig" ]] || { echo "Not a Linux source tree: $src" >&2; exit 1; }
cp "$here/src/kernelx_info.c" "$misc/"
grep -q KERNELX_INFO "$misc/Makefile" ||
  echo 'obj-$(CONFIG_KERNELX_INFO) += kernelx_info.o' >> "$misc/Makefile"
grep -q KERNELX_INFO "$misc/Kconfig" ||
  sed -i '$ i config KERNELX_INFO\n\tbool "KernelX information file (/proc/kernelx)"\n\tdepends on PROC_FS\n\tdefault y\n' "$misc/Kconfig"
