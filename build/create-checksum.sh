#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
[[ $# -eq 1 && -f "$1" ]] || { echo "Usage: $0 path/to/existing.iso" >&2; exit 2; }
file="$(realpath -- "$1")"
output="${file}.sha256"
tmp="${output}.tmp.$$"
trap 'rm -f -- "$tmp"' EXIT
(cd -- "$(dirname -- "$file")" && sha256sum -- "$(basename -- "$file")") > "$tmp"
mv -- "$tmp" "$output"
echo "SHA-256 written: $output"
