#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
LIB_DIR="$ROOT_DIR/config/includes.chroot/usr/local/lib/kernelx-dev"
BIN_DIR="$ROOT_DIR/config/includes.chroot/usr/local/bin"
PROFILE_DIR="$LIB_DIR/profiles"
mkdir -p "$PROFILE_DIR" "$BIN_DIR"
install -m 0644 "$ROOT_DIR/scripts/dev/common.sh" "$LIB_DIR/common.sh"
for source in "$ROOT_DIR/scripts/dev/"*.sh "$ROOT_DIR/scripts/dev/kernelx-dev"; do
  install -m 0755 "$source" "$LIB_DIR/$(basename "$source")"
done
for manifest in "$ROOT_DIR/config/dev-profiles/"*.list; do
  install -m 0644 "$manifest" "$PROFILE_DIR/$(basename "$manifest")"
done
cat > "$BIN_DIR/kernelx-dev" <<'WRAPPER'
#!/bin/sh
exec /usr/local/lib/kernelx-dev/kernelx-dev "$@"
WRAPPER
chmod 0755 "$BIN_DIR/kernelx-dev"
echo "Staged kernelx-dev and $(find "$PROFILE_DIR" -maxdepth 1 -type f -name '*.list' | wc -l) optional profiles into config/includes.chroot."
