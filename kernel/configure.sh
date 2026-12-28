#!/usr/bin/env bash
# Merge the KernelX fragment into a base config and verify every option took effect.
# Usage: kernel/configure.sh <linux-source-dir> <base-config>
set -Eeuo pipefail
here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
src="${1:?linux source dir}"
base="$(readlink -f "${2:?base config}")"
cd "$src"
cp "$base" .config
scripts/kconfig/merge_config.sh -m .config "$here/config/kernelx.config" >/dev/null
scripts/config --set-str LOCALVERSION "-kernelx" \
  --set-str SYSTEM_TRUSTED_KEYS "" --set-str SYSTEM_REVOCATION_KEYS ""
make olddefconfig >/dev/null
missing=0
while IFS= read -r line; do
  grep -qxF "$line" .config || { echo "NOT APPLIED: $line" >&2; missing=1; }
done < <(grep '^CONFIG_' "$here/config/kernelx.config")
(( missing == 0 )) || exit 1
echo "All KernelX kernel options applied."
