# Performance report

## Measured build-host snapshot

At 2026-12-15 validation, the ARM64 host reported 4 CPU threads, 3.8 GiB RAM, 3.3 GiB swap, and approximately 52 GiB free workspace disk. These describe the build host, not a running KernelX image. `logs/performance-20261215-122100.log` preserves the resource snapshot.

A fresh 15:20 +05:30 snapshot reported 4 CPU threads, 3.8 GiB total RAM, 3.3 GiB available RAM, 3.3 GiB swap, and 52 GiB free workspace disk. See `logs/performance-20261215-152058.log`. The build script's 4 GiB total-RAM minimum remains unmet; free disk exceeds its 20 GiB minimum.

The 16:08 snapshot measured `MemTotal=4,007,372 KiB` (3.82 GiB), `MemAvailable=3,489,744 KiB` (3.33 GiB), and 52 GiB free project disk. The enforced guard is 4,194,304 KiB (4 GiB) visible RAM, leaving a 182.6 MiB shortfall. At a nominal 4096 MiB UTM allocation, the observed guest-visible amount is about 183 MiB lower; 4352 MiB is a reasonable first setting to test if the current slider is 4096 MiB. This is an extrapolation, not direct UTM configuration access. With 8 GB physical host RAM, avoid assigning 6 GiB by default; verify macOS memory pressure before any increase. The 4 GiB guard itself has not been validated by an actual build benchmark. Disk requirement passes. Snapshot: `logs/performance-20261215-160852.log`.

## Implemented size and service controls

- Removed broad `xfce4-goodies`; retained a curated desktop selection.
- Excluded Visual Studio Code while retaining Firefox ESR as the default browser; historical package metadata estimated about 908 MiB installed for VS Code and 281 MiB for Firefox. The new package closure and ISO size have not yet been measured.
- Kept all language SDK/compiler profiles out of the target package lists.
- Set `--apt-recommends false` and list required X11/desktop integrations explicitly.
- Retained XZ SquashFS compression. The installed mksquashfs 4.6.1 supports XZ dictionary-size and BCJ options, but not `-Xcompression-level`; KernelX leaves the compressor-specific level unset and uses the tool's supported defaults.
- No essential services were disabled; build-time configuration enables graphical target, LightDM, and NetworkManager only.

## Expected effects (not measured)

These changes should lower package count, storage, idle service activity, and memory use relative to a desktop image bundling development stacks and all Xfce goodies. XZ compression remains selected to keep the root filesystem compressed; image size and compression time have not been measured because no successful image has been built.

The clean-state target APT resolver currently reports 514 new packages, zero removals, and no GCC/G++, language SDK, or optional developer profiles. It does include Debian's `cpp` preprocessor because the Xfce session hard-depends on `x11-xserver-utils`, and `gcc-14-base` as a runtime package. Package count is not an ISO-size measurement.

Target idle RAM, boot time, service list, image size, and desktop launch latency require a later ISO and UTM/hardware run.
