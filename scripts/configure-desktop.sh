#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
log="$ROOT_DIR/logs/desktop-config-$(date +%Y%m%d-%H%M%S).log"
mkdir -p "$ROOT_DIR/logs"
exec > >(tee -a "$log") 2>&1
printf 'KernelX desktop configuration check: %s\n' "$(date -Is)"
for file in \
  config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml \
  config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml \
  config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml \
  config/includes.chroot/etc/skel/.config/xfce4/helpers.rc \
  config/includes.chroot/etc/lightdm/lightdm-gtk-greeter.conf \
  config/includes.chroot/etc/skel/.config/autostart/kernelx-session.desktop; do
  [[ -s "$ROOT_DIR/$file" ]] || { echo "Missing desktop configuration: $file" >&2; exit 1; }
  echo "Verified $file"
done
if command -v xmllint >/dev/null 2>&1; then
  find "$ROOT_DIR/config/includes.chroot/etc/skel/.config/xfce4" -name '*.xml' -print0 | xargs -0 -r -n1 xmllint --noout
else
  python3 - "$ROOT_DIR" <<'PY'
import pathlib, sys, xml.etree.ElementTree as ET
root=pathlib.Path(sys.argv[1])
for path in (root/'config/includes.chroot/etc/skel/.config/xfce4').rglob('*.xml'):
    ET.parse(path)
    print(f'XML parsed: {path.relative_to(root)}')
PY
fi
echo 'Desktop defaults are staged for future live users through /etc/skel.'
echo "Log: $log"
