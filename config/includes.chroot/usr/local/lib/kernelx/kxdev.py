"""Developer checks used by `kx kernel`, `kx doctor` and `kx ports`."""
import os
import shutil
import subprocess
from pathlib import Path


def read(path):
    try:
        return Path(path).read_text().strip()
    except OSError:
        return ""


def kernel_report():
    lines = [f"release: {os.uname().release}"]
    info = read("/proc/kernelx")
    if not info:
        lines.append("This is not the KernelX kernel (no /proc/kernelx).")
        return lines
    lines += info.splitlines()[1:]
    lines.append(f"tcp: {read('/proc/sys/net/ipv4/tcp_congestion_control')}")
    lines.append(f"zswap: {read('/sys/module/zswap/parameters/enabled')}")
    return lines


def doctor():
    """Return (name, ok, hint) rows."""
    watches = int(read("/proc/sys/fs/inotify/max_user_watches") or 0)
    git_email = ""
    if shutil.which("git"):
        git_email = subprocess.run(["git", "config", "--global", "user.email"],
                                   capture_output=True, text=True).stdout.strip()
    free_gb = shutil.disk_usage(Path.home()).free / 1024**3
    return [
        ("git identity", bool(git_email), "git config --global user.email you@example.com"),
        ("ssh key", any(Path.home().glob(".ssh/id_*.pub")), "ssh-keygen -t ed25519"),
        ("file watchers", watches >= 524288, "reboot to load /etc/sysctl.d/91-kernelx-developer.conf"),
        ("disk space", free_gb >= 5, "less than 5 GB free"),
        ("KVM", os.path.exists("/dev/kvm"), "no hardware virtualisation (normal inside many VMs)"),
    ]
