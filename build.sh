#!/usr/bin/env bash
# One command: dependencies -> validate -> build -> verify.
set -Eeuo pipefail
cd "$(dirname -- "$(readlink -f -- "$0")")"
usage() { echo "Usage: sudo ./build.sh [--fresh]
  --fresh  run 'lb clean' first (required after changing package lists or includes)"; }
fresh=false
case "${1:-}" in
  '') ;;
  --fresh) fresh=true ;;
  -h|--help) usage; exit 0 ;;
  *) usage >&2; exit 2 ;;
esac
[[ $EUID -eq 0 ]] || { echo 'Run with sudo.' >&2; exit 1; }
arch="$(dpkg --print-architecture)"
[[ "$arch" == arm64 || "$arch" == amd64 ]] || { echo 'Build host must be ARM64 or AMD64.' >&2; exit 1; }
grep -q '^VERSION_CODENAME=trixie' /etc/os-release || { echo 'Build host must be Debian 13 Trixie.' >&2; exit 1; }

echo '== 1/4 Dependencies'; ./scripts/install-build-dependencies.sh
if $fresh; then echo '== Cleaning previous build state (package cache is kept)'; lb clean; fi
echo '== 2/4 Staging'; ./scripts/stage-dev-manager.sh; ./scripts/apply-branding.sh
./scripts/select-target.sh
echo '== 3/4 Build (includes pre-build validation)'; ./build/build-iso.sh --generate
echo '== 4/4 Verify'
iso="output/KernelX-OS-1.0.0-$arch.iso"
./build/verify-checksum.sh "$iso" "$iso.sha256"
./build/validate-iso.sh "$iso"
echo "Ready: $PWD/$iso"
