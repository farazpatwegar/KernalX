# KernelX kernel

The Debian kernel source plus KernelX options and one driver.

    ./kernel/build.sh                  # on Debian 13 ARM64, as a normal user with sudo
    sudo apt install ./kernel/out/*.deb
    sudo reboot
    kx kernel

The old kernel stays in the GRUB menu. The new kernel is unsigned, so disable Secure Boot.

| Path | Purpose |
|---|---|
| `kernel/config/kernelx.config` | Kernel options |
| `kernel/src/kernelx_info.c` | `/proc/kernelx` driver |
| `kernel/apply.sh` | Adds the driver to a source tree |
| `kernel/configure.sh` | Merges and verifies options |

The ISO ships the stock Debian kernel unless built with `KERNELX_KERNEL=custom` (see docs/pc.md).
Linux is GPLv2: if you distribute these packages, publish the matching source.
