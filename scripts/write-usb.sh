#!/usr/bin/env bash
# Write the KernelX ISO to a USB drive (Linux or macOS). ERASES the target.
set -Eeuo pipefail
die() { echo "ERROR: $*" >&2; exit 1; }
[[ $# -eq 2 ]] || die "Usage: sudo $0 path/to/KernelX.iso /dev/sdX   (macOS: /dev/diskN)"
iso=$1 dev=$2
[[ -f $iso ]] || die "ISO not found: $iso"
[[ $EUID -eq 0 ]] || die 'Run with sudo.'

if [[ -f $iso.sha256 ]]; then
  want=$(awk '{print $1; exit}' "$iso.sha256")
  if command -v sha256sum >/dev/null; then got=$(sha256sum "$iso"); else got=$(shasum -a 256 "$iso"); fi
  [[ ${got%% *} == "$want" ]] || die 'Checksum mismatch. Do not use this ISO.'
  echo 'Checksum OK.'
else
  echo "WARNING: $iso.sha256 not found; integrity not checked."
fi

os=$(uname -s)
if [[ $os == Darwin ]]; then
  [[ $dev =~ ^/dev/disk[0-9]+$ ]] || die 'Give the whole disk, e.g. /dev/disk4'
  info=$(diskutil info "$dev") || die "Cannot read $dev"
  grep -Eq 'Device Location: +External' <<<"$info" || die "$dev is not an external disk."
  grep -Eq 'Virtual: +Yes' <<<"$info" && die "$dev is a virtual disk."
  diskutil list "$dev"
else
  [[ -b $dev ]] || die "$dev is not a block device."
  [[ $(lsblk -dno TYPE "$dev") == disk ]] || die 'Give the whole disk, not a partition.'
  [[ $(lsblk -dno TRAN "$dev") == usb || $(lsblk -dno RM "$dev" | tr -d ' ') == 1 ]] || die "$dev is not a USB/removable drive."
  if lsblk -nro MOUNTPOINT "$dev" | grep -Eq '^(/|/boot|/boot/efi|/home|\[SWAP\])$'; then die "$dev holds the running system."; fi
  lsblk -o NAME,SIZE,MODEL,MOUNTPOINT "$dev"
fi

read -rp "EVERYTHING on $dev will be erased. Type $dev to continue: " answer
[[ $answer == "$dev" ]] || die 'Cancelled.'

if [[ $os == Darwin ]]; then
  diskutil unmountDisk "$dev"
  dd if="$iso" of="${dev/disk/rdisk}" bs=4m
  sync; diskutil eject "$dev"
else
  while read -r part; do [[ -n $part ]] && umount "$part"; done < <(lsblk -nrpo NAME,MOUNTPOINT "$dev" | awk '$2 {print $1}')
  dd if="$iso" of="$dev" bs=4M conv=fsync status=progress
  sync
fi
echo 'Done. You can remove the drive.'
