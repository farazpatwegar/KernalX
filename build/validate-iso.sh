#!/usr/bin/env bash
set -Eeuo pipefail
[[ $# -eq 1 ]] || { echo "Usage: $0 path/to/image.iso" >&2; exit 2; }
image="$(realpath -- "$1")"
[[ -f "$image" ]] || { echo "ISO not found: $image" >&2; exit 1; }
command -v xorriso >/dev/null || { echo 'xorriso is required for ISO inspection.' >&2; exit 1; }
report="$(xorriso -indev "$image" -report_system_area plain -report_el_torito as_mkisofs 2>&1)" || { printf '%s\n' "$report" >&2; exit 1; }
printf '%s\n' "$report"
if ! grep -Eiq 'UEFI|EFI|0xef' <<< "$report"; then
  echo 'No EFI boot entry was reported. Verify ARM64 UEFI boot contents manually.' >&2
  exit 1
fi
echo 'EFI boot metadata is present. ARM64 firmware boot still requires a UTM or hardware test.'
