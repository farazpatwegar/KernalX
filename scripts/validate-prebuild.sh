#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$ROOT_DIR/logs"
log="${KERNELX_VALIDATION_LOG:-$ROOT_DIR/logs/prebuild-validation.log}"
apt_simulation_log="${KERNELX_APT_SIMULATION_LOG:-$ROOT_DIR/logs/apt-target-simulation.log}"
mkdir -p "$(dirname -- "$log")" "$(dirname -- "$apt_simulation_log")"
exec > >(tee "$log") 2>&1
fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { echo "PASS: $*"; }
echo "KernelX pre-build validation (non-generating): $(date -Is)"
command -v rg >/dev/null 2>&1 || fail 'ripgrep (rg) is required on PATH; install the ripgrep build-host dependency'
pass "ripgrep available at $(command -v rg)"
ARCH="$(dpkg --print-architecture)"
[[ "$ARCH" == arm64 || "$ARCH" == amd64 ]] || fail 'host architecture is not ARM64 or AMD64'
. /etc/os-release
[[ "${VERSION_CODENAME:-}" == trixie ]] || fail 'host is not Debian 13 Trixie'
pass "Host platform ${PRETTY_NAME}; $(dpkg --print-architecture)"
if [[ -e "$ROOT_DIR/output/KernelX-OS-1.0.0-$ARCH.iso" ]]; then
  pass 'Existing release ISO will be verified and archived by the explicit build wrapper'
else
  pass 'No existing release ISO'
fi
for file in auto/config config/kernelx.conf config/package-lists/base.list config/package-lists/desktop.list config/package-lists/developer.list config/package-lists/mobile.list; do [[ -s "$ROOT_DIR/$file" ]] || fail "missing $file"; done
pass 'Required live-build configuration and package lists exist'
for obsolete_repo_file in "$ROOT_DIR/config/archives/microsoft-code.list" "$ROOT_DIR/config/archives/microsoft-code.key"; do
  [[ ! -e "$obsolete_repo_file" ]] || fail "obsolete VS Code APT source/key is still staged: $obsolete_repo_file"
done
if [[ -d "$ROOT_DIR/config/archives" ]] && rg --hidden -n -i 'packages\.microsoft\.com/repos/code' "$ROOT_DIR/config/archives"; then
  fail 'obsolete Microsoft VS Code APT source remains in config/archives'
fi
command -v mksquashfs >/dev/null 2>&1 || fail 'mksquashfs is required to validate the configured SquashFS compressor'
rg -Fq -- "--chroot-squashfs-compression-level ''" "$ROOT_DIR/auto/config" || fail 'auto/config must explicitly clear stale generic compression level for XZ'
squashfs_help="$(mksquashfs -help 2>&1)" || fail 'could not read installed mksquashfs options'
xz_options="$(awk '
  /Compressors available and compressor specific options:/ { detailed=1; next }
  detailed && /^[[:space:]]*xz$/ { in_xz=1; next }
  detailed && in_xz && /^[[:space:]]*zstd$/ { exit }
  detailed && in_xz { print }
' <<< "$squashfs_help")"
[[ -n "$xz_options" ]] || fail 'installed mksquashfs does not advertise XZ compressor options'
rg -q -- '-Xdict-size' <<< "$xz_options" || fail 'installed mksquashfs XZ options are missing -Xdict-size'
rg -q -- '-Xbcj' <<< "$xz_options" || fail 'installed mksquashfs XZ options are missing -Xbcj'
if rg -q -- '-Xcompression-level' <<< "$xz_options"; then
  fail 'installed mksquashfs unexpectedly advertises -Xcompression-level for XZ; review the selected build configuration'
fi
pass "mksquashfs $(mksquashfs -version 2>&1 | head -n 1) supports XZ without a generic compression-level option"
for file in \
  config/bootloaders/grub-pc/splash.svg config/bootloaders/grub-pc/splash.png \
  config/bootloaders/grub-pc/live-theme/theme.txt \
  config/bootloaders/grub-pc/install_gui.cfg \
  config/bootloaders/grub-pc/install_start_gui.cfg \
  config/bootloaders/grub-pc/install_text.cfg \
  config/bootloaders/grub-pc/install_start_text.cfg \
  branding/assets/kernelx-installer-banner.svg branding/assets/kernelx-installer-banner.png \
  config/includes.chroot/etc/lightdm/lightdm-gtk-greeter.conf \
  config/includes.chroot/etc/lightdm/lightdm.conf.d/50-kernelx-live.conf \
  config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml \
  config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml \
  config/includes.chroot/etc/skel/.config/xfce4/helpers.rc \
  config/includes.chroot/usr/share/backgrounds/kernelx-default.png \
  config/includes.chroot/usr/share/plymouth/themes/kernelx/kernelx.plymouth \
  config/includes.chroot/usr/share/applications/kernelx-hub.desktop \
  config/includes.chroot/usr/lib/os-release config/includes.chroot/usr/local/bin/kernelx-dev; do
  [[ -s "$ROOT_DIR/$file" ]] || fail "missing staged integration: $file"
done
lightdm_live_config="$ROOT_DIR/config/includes.chroot/etc/lightdm/lightdm.conf.d/50-kernelx-live.conf"
rg -Fq '[Seat:*]' "$lightdm_live_config" || fail 'LightDM live seat is not configured'
rg -Fq 'autologin-user=kernelx' "$lightdm_live_config" || fail 'live user autologin is not configured'
rg -Fq 'autologin-user-timeout=0' "$lightdm_live_config" || fail 'live user autologin is not immediate'
rg -Fq 'autologin-session=xfce' "$lightdm_live_config" || fail 'live user autologin session is not Xfce'
rg -Fq 'user-session=xfce' "$lightdm_live_config" || fail 'LightDM live user session is not Xfce'
rg -Fq 'WebBrowser=firefox' "$ROOT_DIR/config/includes.chroot/etc/skel/.config/xfce4/helpers.rc" || fail 'Firefox ESR is not configured as the default Xfce browser'
greeter_config="$ROOT_DIR/config/includes.chroot/etc/lightdm/lightdm-gtk-greeter.conf"
rg -Fq 'logo=/usr/share/icons/hicolor/512x512/apps/kernelx.png' "$greeter_config" || fail 'LightDM greeter does not use the KernelX logo'
rg -Fq 'PRETTY_NAME="KernelX OS 1.0.0"' "$ROOT_DIR/config/includes.chroot/usr/lib/os-release" || fail 'system identity does not use KernelX branding'
rg -Fq 'KERNELX OS' "$ROOT_DIR/config/bootloaders/grub-pc/splash.svg" || fail 'GRUB splash artwork does not use KernelX branding'
for installer_template in install_gui.cfg install_start_gui.cfg install_text.cfg install_start_text.cfg; do
  rg -Fq 'KernelX OS' "$ROOT_DIR/config/bootloaders/grub-pc/$installer_template" || fail "installer GRUB template is not KernelX branded: $installer_template"
done
python3 - "$ROOT_DIR/branding/assets/kernelx-installer-banner.png" <<'PY'
import struct, sys
data=open(sys.argv[1], 'rb').read(24)
if data[:8] != b'\x89PNG\r\n\x1a\n' or struct.unpack('>II', data[16:24]) != (800, 75):
    raise SystemExit('FAIL: KernelX installer banner must be an 800x75 PNG')
print('PASS: KernelX installer banner is an 800x75 PNG')
PY
installer_logo_dir="$ROOT_DIR/config/includes.installer/usr/share/graphics"
if [[ -d "$installer_logo_dir" ]]; then
  for logo in logo_debian.png logo_debian_dark.png logo_installer.png logo_installer_dark.png; do
    [[ -s "$installer_logo_dir/$logo" ]] || fail "missing staged KernelX installer logo: $logo"
    cmp -s "$ROOT_DIR/branding/assets/kernelx-installer-banner.png" "$installer_logo_dir/$logo" || fail "installer logo is not the KernelX source image: $logo"
  done
fi
rg -Fq 'live-config' "$ROOT_DIR/config/package-lists/base.list" || fail 'live-config user setup package is not selected'
rg -Fq 'boot=live components quiet splash username=kernelx' "$ROOT_DIR/auto/config" || fail 'live user creation is not enabled on the live boot command line'
rg -Fq 'boot=live components memtest noapic noapm nodma nomce nosmp nosplash vga=788 username=kernelx' "$ROOT_DIR/auto/config" || fail 'fail-safe live boot does not create the same kernelx account'
rg -Fq 'user-fullname=\"KernelX Live User\"' "$ROOT_DIR/auto/config" || fail 'live user full name is not correctly quoted in the boot command line'
rg -q 'persistence' "$ROOT_DIR/auto/config" || fail 'persistence readiness boot option is missing'
rg -q 'NetworkManager.service' "$ROOT_DIR/config/hooks/live/0100-kernelx-desktop.hook.chroot" || fail 'NetworkManager is not enabled in target'
for program in kx kernelx-hub kernelx-palette kernelx-stats kernelx-session kernelx-wallpaper; do
  [[ -x "$ROOT_DIR/config/includes.chroot/usr/local/bin/$program" ]] || fail "KernelX program missing or not executable: $program"
done
[[ -s "$ROOT_DIR/config/includes.chroot/usr/lib/systemd/system/kernelx-installed-cleanup.service" ]] || fail 'installed-system autologin cleanup unit is missing'
pass 'Bootloader, live user, desktop, networking, persistence, manager, and branding inputs exist'
rg -q 'desktop-image: "splash.png"' "$ROOT_DIR/config/bootloaders/grub-pc/theme.txt" || fail 'GRUB theme does not reference its staged splash image'
rg -q 'desktop-image: "\.\./splash.png"' "$ROOT_DIR/config/bootloaders/grub-pc/live-theme/theme.txt" || fail 'live GRUB theme does not reference its staged splash image'
cmp -s "$ROOT_DIR/branding/assets/kernelx-default-wallpaper.png" "$ROOT_DIR/config/bootloaders/grub-pc/splash.png" || fail 'GRUB splash does not match the source KernelX wallpaper'
pass 'GRUB theme splash references resolve to the reproducibly staged PNG'
# The copies shipped in the chroot must match all manager scripts and manifests under source control.
for source in "$ROOT_DIR"/scripts/dev/*.sh "$ROOT_DIR/scripts/dev/kernelx-dev"; do
  staged="$ROOT_DIR/config/includes.chroot/usr/local/lib/kernelx-dev/$(basename "$source")"
  cmp -s "$source" "$staged" || fail "staged developer manager file is stale: $(basename "$source")"
done
for source in "$ROOT_DIR"/config/dev-profiles/*.list; do
  staged="$ROOT_DIR/config/includes.chroot/usr/local/lib/kernelx-dev/profiles/$(basename "$source")"
  cmp -s "$source" "$staged" || fail "staged developer profile is stale: $(basename "$source")"
done
staged_cli="$ROOT_DIR/config/includes.chroot/usr/local/bin/kernelx-dev"
[[ -x "$staged_cli" ]] || fail 'staged kernelx-dev command wrapper is missing or not executable'
rg -Fq 'exec /usr/local/lib/kernelx-dev/kernelx-dev "$@"' "$staged_cli" || fail 'staged kernelx-dev command wrapper is invalid'
pass 'Developer manager scripts, wrapper, and all optional profile manifests match their staged copies'
# Resolve packages using isolated Debian ARM64 indexes. This does
# not modify the host's configured APT sources, indexes, or installed packages.
external_apt_tmp="$(mktemp -d)"
trap 'rm -rf "$external_apt_tmp"' EXIT
mkdir -p "$external_apt_tmp/lists/partial"
cat > "$external_apt_tmp/sources.list" <<EOF
deb [arch=$ARCH] http://deb.debian.org/debian trixie main contrib non-free-firmware
deb [arch=$ARCH] http://security.debian.org/debian-security trixie-security main contrib non-free-firmware
EOF
apt_options=(
  -o "Dir::Etc::sourcelist=$external_apt_tmp/sources.list"
  -o Dir::Etc::sourceparts=-
  -o "Dir::State::lists=$external_apt_tmp/lists"
  -o Dir::State::status=/dev/null
  -o "APT::Architecture=$ARCH"
  -o APT::Install-Recommends=false
  -o "Dir::Cache::pkgcache=$external_apt_tmp/pkgcache.bin"
  -o "Dir::Cache::srcpkgcache=$external_apt_tmp/srcpkgcache.bin"
)
apt-get "${apt_options[@]}" update
# Parse package manifests and ensure developer tools remain optional.
while IFS= read -r list; do
  awk 'NF && $1 !~ /^#/ {if ($1 !~ /^[a-z0-9][a-z0-9+.-]*$/) exit 1}' "$list" || fail "invalid package list syntax: $list"
  while IFS= read -r package; do
    [[ -n "$package" ]] || continue
    candidate="$(apt-cache "${apt_options[@]}" policy "$package" | awk '/Candidate:/ {print $2; exit}')"
    [[ -n "$candidate" && "$candidate" != '(none)' ]] || fail "no package candidate for $package"
    architecture="$(apt-cache "${apt_options[@]}" show "$package=$candidate" 2>/dev/null | awk '/^Architecture:/ {print $2; exit}')"
    [[ "$architecture" == "$ARCH" || "$architecture" == all ]] || fail "$package candidate is not $ARCH/all (${architecture:-unknown})"
    printf 'APT candidate: %-30s %s (%s)\n' "$package" "$candidate" "$architecture"
  done < <(awk 'NF && $1 !~ /^#/ {print $1}' "$list")
done < <(find "$ROOT_DIR/config/package-lists" -maxdepth 1 -name '*.list' -print | sort)
rg -Fxq 'firefox-esr' "$ROOT_DIR/config/package-lists/desktop.list" || fail 'Firefox ESR is not included as the default browser'
if rg -ni '^[[:space:]]*code([[:space:]]|$)' "$ROOT_DIR/config/package-lists"; then fail 'Visual Studio Code must remain outside the base image'; fi
pass 'Firefox ESR is the default browser; Visual Studio Code remains optional'
if rg -ni '^(android-sdk|android-studio|default-jdk|openjdk|nodejs|npm|php|composer|python3-(dev|pip)|build-essential|gcc|g\+\+|docker|rustc|cargo|golang|gradle|maven|react-native)([[:space:]]|$)' "$ROOT_DIR/config/package-lists"/{base,desktop,developer,mobile}.list; then fail 'optional developer dependencies found in automatic ISO lists'; fi
pass 'Language SDKs and compiler toolchains remain outside automatic ISO packages'
# Check package dependency resolution without applying changes.
packages="$(awk 'NF && $1 !~ /^#/ {print $1}' "$ROOT_DIR/config/package-lists"/{base,desktop}.list | sort -u | tr '\n' ' ')"
apt-get "${apt_options[@]}" -s install $packages > "$apt_simulation_log" || fail 'APT target package simulation failed'
! rg -q '^Inst pulseaudio ' "$apt_simulation_log" || fail 'PulseAudio conflicts with the selected PipeWire profile'
! rg -q '^Remv ' "$apt_simulation_log" || fail 'Target APT transaction would remove packages'
! rg -q '^Inst code ' "$apt_simulation_log" || fail 'clean target dependency closure contains optional Visual Studio Code'
if rg -q '^Inst (build-essential|gcc|g\+\+|nodejs|npm|python3-pip|python3-venv|php-cli|composer|openjdk|rustc|cargo|golang-go|docker\.io|android-sdk) ' "$apt_simulation_log"; then fail 'clean target dependency closure contains a development toolchain'; fi
pass 'Clean-target APT dependency simulation completed without installation (matching apt-recommends=false)'
# Parse every project shell entry and verify executability of operational scripts.
while IFS= read -r file; do bash -n "$file" || fail "shell syntax error in $file"; done < <(find "$ROOT_DIR/scripts" "$ROOT_DIR/build" "$ROOT_DIR/auto" "$ROOT_DIR/config/hooks" -type f \( -name '*.sh' -o -name 'config' -o -name '*.hook.chroot' \) | sort)
for file in "$ROOT_DIR/auto/config" "$ROOT_DIR/build/build-iso.sh" "$ROOT_DIR/build/prepare-build.sh" "$ROOT_DIR/scripts/validate-prebuild.sh" "$ROOT_DIR/scripts/configure-desktop.sh" "$ROOT_DIR/scripts/apply-branding.sh" "$ROOT_DIR/scripts/optimize-system.sh" "$ROOT_DIR/config/hooks/live/0200-kernelx-branding.hook.chroot"; do [[ -x "$file" ]] || fail "not executable: $file"; done
pass 'Shell syntax and executable modes are valid'
python3 - "$ROOT_DIR" <<'PY'
import pathlib, sys, xml.etree.ElementTree as ET
root=pathlib.Path(sys.argv[1])
# Validate KernelX-authored XML only. A failed/partial build leaves unpacked
# Debian package assets below chroot/ and cache/, which are not project inputs.
for base in (root/'config/includes.chroot', root/'branding/assets'):
    for p in base.rglob('*.xml'):
        ET.parse(p)
for p in (root/'branding/assets').glob('*.svg'): ET.parse(p)
ET.parse(root/'config/bootloaders/grub-pc/splash.svg')
print('PASS: XML and SVG documents parse')
PY
# Configure live-build in a temporary copy. This does not invoke lb build.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp" "$external_apt_tmp"' EXIT
cp -a "$ROOT_DIR/auto" "$ROOT_DIR/config" "$tmp/"
(cd "$tmp" && ./auto/config)
[[ -f "$tmp/config/binary" ]] || fail 'lb config did not generate config/binary'
rg -q "LB_ARCHITECTURE=\"$ARCH\"" "$tmp/config/bootstrap" || fail "live-build architecture is not $ARCH"
rg -q 'LB_IMAGE_TYPE="iso(-hybrid)?"' "$tmp/config/binary" || fail 'binary image is not ISO'
rg -q 'LB_BOOTLOADERS="(grub-pc[ ,])?grub-efi"' "$tmp/config/binary" || fail 'UEFI GRUB bootloader not selected'
rg -q 'LB_DEBIAN_INSTALLER="live"' "$tmp/config/binary" || fail 'live installer is not enabled'
rg -q 'LB_CHROOT_FILESYSTEM="squashfs"' "$tmp/config/chroot" || fail 'SquashFS not selected'
rg -q 'LB_CHROOT_SQUASHFS_COMPRESSION_TYPE="xz"' "$tmp/config/chroot" || fail 'XZ SquashFS compression not selected'
if rg -q '^LB_CHROOT_SQUASHFS_COMPRESSION_LEVEL="[^"]+"$' "$tmp/config/chroot"; then fail 'generated XZ configuration sets unsupported generic compression level'; fi
rg -q 'LB_UEFI_SECURE_BOOT="auto"' "$tmp/config/binary" || fail 'UEFI support configuration not selected'
rg -Fq 'LB_BOOTAPPEND_LIVE="boot=live components quiet splash username=kernelx' "$tmp/config/binary" || fail 'generated live boot command line does not create the kernelx user'
rg -Fq 'LB_BOOTAPPEND_LIVE_FAILSAFE="boot=live components memtest noapic noapm nodma nomce nosmp nosplash vga=788 username=kernelx' "$tmp/config/binary" || fail 'generated fail-safe command line does not create the kernelx user'
rg -Fq 'user-fullname=\"KernelX Live User\"' "$tmp/config/binary" || fail 'generated live boot command line does not preserve the live user full name'
bash -c 'source "$1"; [[ "$LB_BOOTAPPEND_LIVE" == *username=kernelx* && "$LB_BOOTAPPEND_LIVE" == *"user-fullname=\"KernelX Live User\""* ]]' _ "$tmp/config/binary" || fail 'generated live boot command line does not parse to the intended live user settings'
pass "live-build configuration resolves $ARCH, ISO, GRUB, and SquashFS"
# Build-host prerequisites, resources, and selected package summary.
"$ROOT_DIR/scripts/dependency-check.sh"
free_kb="$(df -Pk "$ROOT_DIR" | awk 'NR==2 {print $4}')"
mem_kb="$(awk '/MemTotal:/ {print $2}' /proc/meminfo)"
printf 'Build resources: %.1f GiB free disk, %.1f GiB RAM, %s CPU threads\n' "$(awk -v n="$free_kb" 'BEGIN{print n/1048576}')" "$(awk -v n="$mem_kb" 'BEGIN{print n/1048576}')" "$(getconf _NPROCESSORS_ONLN)"
pass 'Available resources were measured; ISO generation was not started'
echo "Validation complete. Log: $log"
