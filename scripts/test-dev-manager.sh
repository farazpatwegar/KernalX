#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_FILE="${KERNELX_TEST_LOG:-$ROOT_DIR/logs/phase4-dev-manager-test.log}"
mkdir -p "$ROOT_DIR/logs"
mkdir -p "$(dirname -- "$LOG_FILE")"
exec > >(tee -a "$LOG_FILE") 2>&1
MANAGER="$ROOT_DIR/scripts/dev/kernelx-dev"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { echo "PASS: $*"; }

echo "KernelX Developer Manager acceptance checks: $(date -Is)"
before="$TEST_DIR/packages.before"
after="$TEST_DIR/packages.after"
dpkg-query -W -f='${binary:Package} ${db:Status-Abbrev}\n' | sort > "$before"

for test_script in "$ROOT_DIR"/scripts/dev/*.sh "$MANAGER" "$ROOT_DIR/scripts/stage-dev-manager.sh" "$ROOT_DIR/scripts/test-dev-manager.sh"; do
  bash -n "$test_script" || fail "shell syntax: $test_script"
done
pass 'shell syntax'

"$MANAGER" help | rg 'install <name>' >/dev/null || fail 'help output'
"$MANAGER" list | rg 'react-native' >/dev/null || fail 'profile list output'
"$MANAGER" status | rg 'ENVIRONMENT' >/dev/null || fail 'status output'
pass 'help, list, and status commands'

command -v script >/dev/null 2>&1 || fail 'pseudo-terminal utility is required to check menu'
script -q -e -c "$MANAGER" /dev/null <<< 'q' > "$TEST_DIR/menu.out"
rg -q 'KernelX Developer Manager' "$TEST_DIR/menu.out" || fail 'interactive menu output'
pass 'interactive menu and exit selection'

source "$ROOT_DIR/scripts/dev/common.sh"
if bash -c 'source "$1"; apt-get() { printf "%s\n" "Remv dependent-app [1.0]" "Remv owned-package [1.0]"; }; kx_dev_simulate remove owned-package' _ "$ROOT_DIR/scripts/dev/common.sh" > "$TEST_DIR/remove-dependency.out" 2>&1; then
  fail 'refusal to remove packages that depend on the manager-owned package'
fi
rg -q 'APT would also remove unrequested packages: dependent-app' "$TEST_DIR/remove-dependency.out" || fail 'unexpected removal dependency message'
bash -c 'source "$1"; apt-get() { printf "%s\n" "Remv owned-package [1.0]"; }; kx_dev_simulate remove owned-package' _ "$ROOT_DIR/scripts/dev/common.sh" > "$TEST_DIR/remove-owned-only.out" 2>&1 || fail 'allow removal of only the requested manager-owned package'
pass 'removal simulation refuses unrelated reverse-dependency removals'

while IFS= read -r profile; do
  manifest="$(kx_dev_manifest "$profile")"
  [[ -s "$manifest" ]] || fail "empty profile manifest: $profile"
  mapfile -t packages < <(kx_dev_read_manifest "$manifest")
  ((${#packages[@]})) || fail "no parsed packages: $profile"
  kx_dev_check_packages "${packages[@]}" >/dev/null || fail "Debian 13 ARM64 package compatibility: $profile"
  kx_dev_simulate install "${packages[@]}" >/dev/null || fail "APT dependency simulation: $profile"
  pass "manifest, ARM64 candidates, and dry-run dependency resolution: $profile"
done < <(kx_dev_names)

if rg -v '^\s*(#|$)' "$ROOT_DIR/config/package-lists/developer.list" "$ROOT_DIR/config/package-lists/mobile.list" "$ROOT_DIR/config/package-lists/desktop.list" | rg -v '^config.*:python3-gi$|^python3-gi$' | rg -i 'gcc|g\+\+|build-essential|python|node|npm|java|jdk|php|composer|rust|cargo|golang|docker|podman|android-sdk|cmake|ninja|gdb|pipx|gradle|maven'; then
  fail 'developer tools remain in automatic target package lists'
fi
pass 'automatic target package lists exclude optional developer profiles'

# Stub the package database function to exercise the already-installed short circuit without installing anything.
bash -c 'source "$1"; kx_dev_package_installed() { return 0; }; kx_dev_install node --dry-run' _ "$ROOT_DIR/scripts/dev/common.sh" > "$TEST_DIR/already.out" 2>&1
rg -q 'already installed; nothing to do' "$TEST_DIR/already.out" || fail 'already-installed detection'
pass 'already-installed detection'

if HOME="$TEST_DIR/home" XDG_STATE_HOME="$TEST_DIR/state" "$MANAGER" remove node --dry-run > "$TEST_DIR/remove-manual.out" 2>&1; then
  fail 'refusal to remove software not recorded by the manager'
fi
rg -q 'refusing to remove manually installed software' "$TEST_DIR/remove-manual.out" || fail 'safe removal guard'
pass 'safe removal guard for manually installed packages'

# Stub Podman as installed to confirm Docker is not added alongside it.
if bash -c 'source "$1"; kx_dev_package_installed() { [[ "$1" == podman ]]; }; kx_dev_install docker --dry-run' _ "$ROOT_DIR/scripts/dev/common.sh" > "$TEST_DIR/conflict.out" 2>&1; then
  fail 'Docker/Podman conflict detection'
fi
rg -q 'Podman is already installed' "$TEST_DIR/conflict.out" || fail 'Docker/Podman conflict message'
pass 'container runtime conflict detection'

mkdir -p "$TEST_DIR/fakebin" "$TEST_DIR/home" "$TEST_DIR/state"
printf '%s\n' '#!/bin/sh' 'exit 2' > "$TEST_DIR/fakebin/getent"
chmod +x "$TEST_DIR/fakebin/getent"
if PATH="$TEST_DIR/fakebin:$PATH" HOME="$TEST_DIR/home" XDG_STATE_HOME="$TEST_DIR/state" "$MANAGER" install node --dry-run > "$TEST_DIR/network.out" 2>&1; then
  fail 'missing-network handling'
fi
rg -q 'Network check failed' "$TEST_DIR/network.out" || fail 'missing-network error message'
pass 'missing-network handling'

rm "$TEST_DIR/fakebin/getent"
cat > "$TEST_DIR/fakebin/df" <<'DF'
#!/bin/sh
printf 'Filesystem 1024-blocks Used Available Capacity Mounted on\nfake 100 99 1 99%% /\n'
DF
chmod +x "$TEST_DIR/fakebin/df"
if PATH="$TEST_DIR/fakebin:$PATH" HOME="$TEST_DIR/home" XDG_STATE_HOME="$TEST_DIR/state" "$MANAGER" install node --dry-run > "$TEST_DIR/disk.out" 2>&1; then
  fail 'insufficient-disk handling'
fi
rg -q 'Insufficient disk space' "$TEST_DIR/disk.out" || fail 'insufficient-disk error message'
pass 'insufficient-disk handling'

# Refusal is exercised in a pseudo-terminal; APT simulation may run, but installation is never invoked.
(sleep 4; printf 'n\n') | HOME="$TEST_DIR/home" XDG_STATE_HOME="$TEST_DIR/state" script -q -e -c "$MANAGER install node" /dev/null > "$TEST_DIR/cancel.out"
tr -d '\r' < "$TEST_DIR/cancel.out" > "$TEST_DIR/cancel.clean"
rg -q 'Cancelled; no packages were installed' "$TEST_DIR/cancel.clean" || fail 'safe cancellation'
pass 'safe cancellation'

HOME="$TEST_DIR/home" XDG_STATE_HOME="$TEST_DIR/state" "$MANAGER" install node --dry-run > "$TEST_DIR/repeat1.out" 2>&1
HOME="$TEST_DIR/home" XDG_STATE_HOME="$TEST_DIR/state" "$MANAGER" install node --dry-run > "$TEST_DIR/repeat2.out" 2>&1
rg -q 'Dry run complete; no packages were installed' "$TEST_DIR/repeat1.out" || fail 'first repeatable dry run'
rg -q 'Dry run complete; no packages were installed' "$TEST_DIR/repeat2.out" || fail 'second repeatable dry run'
pass 'repeatable dry-run execution'

HOME="$TEST_DIR/home" XDG_STATE_HOME="$TEST_DIR/state" "$MANAGER" install php --extensions curl,mbstring --dry-run > "$TEST_DIR/php-extensions.out" 2>&1
rg -q 'Packages to install:.*php-curl php-mbstring' "$TEST_DIR/php-extensions.out" || fail 'PHP extension selection'
rg -q 'Dry run complete; no packages were installed' "$TEST_DIR/php-extensions.out" || fail 'PHP extension dry run'
pass 'user-selected PHP extension dry run'

find "$TEST_DIR/state" -type f -name 'kernelx-dev-*.log' -print -quit | rg -q . || fail 'operation logging'
pass 'user-state operation logging'

dpkg-query -W -f='${binary:Package} ${db:Status-Abbrev}\n' | sort > "$after"
cmp -s "$before" "$after" || fail 'package database changed during no-install tests'
pass 'no optional packages installed during tests'
echo "All Phase 4 acceptance checks passed. Log: $LOG_FILE"
