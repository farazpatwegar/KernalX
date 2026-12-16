#!/usr/bin/env bash
set -Eeuo pipefail
[ "$#" -eq 2 ] || { echo "Usage: $0 path/to/image.iso path/to/checksum.sha256" >&2; exit 2; }
checksum="$(realpath -- "$2")"
(cd -- "$(dirname -- "$1")" && sha256sum --check "$checksum")
