# Bootloader configuration

`grub-pc/` contains the shared GRUB configuration inputs used by Debian live-build for GRUB EFI, including ARM64 UEFI. `theme.txt` and `live-theme/theme.txt` both reference `splash.png`; `scripts/apply-branding.sh` stages the original KernelX wallpaper at that path for GRUB's PNG-capable theme renderer. `splash.svg` remains the editable vector artwork source. No x86 ISOLINUX configuration is included. The configured path has been confirmed against the installed Debian 13 live-build scripts; boot behavior still requires a generated ISO and UEFI test.
