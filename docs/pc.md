# KernelX on a Windows PC (x86-64)

## Get the ISO
Either push `feature/kernelx-pc` (the **Build ISO** workflow runs under Actions) or, on a Debian 13 amd64
machine or VM:

    sudo ./build.sh --fresh                          # stock Debian kernel
    ./kernel/build.sh                                # optional: KernelX kernel
    sudo KERNELX_KERNEL=custom ./build.sh --fresh    # ISO with that kernel

## Boot it
1. Back up your files and save your BitLocker recovery key.
2. Write the ISO to a USB stick with Rufus (choose DD mode) or balenaEtcher.
3. Turn off Secure Boot if you use the KernelX kernel (it is unsigned).
4. Open the boot menu at power-on (often F12, F9 or Esc) and pick the USB stick.
5. Try the live session first. Installing to disk can erase Windows.
