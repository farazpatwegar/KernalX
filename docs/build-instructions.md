# Build instructions

The project targets a Debian 13 Trixie ARM64 build host. `config/package-lists/build-host.list` records host-only tools. `scripts/dependency-check.sh` verifies them. `build/prepare-build.sh` stages the developer manager and performs non-generating preparation.

Run non-generating validation with:

```sh
./scripts/validate-prebuild.sh
```

The validator checks configuration, ARM64 package candidates, APT dependency simulation, shell syntax and modes, desktop XML/SVG, dependency tools, branding staging parity, and UEFI/SquashFS settings resolved by `lb config` in a temporary directory. It does not invoke `lb build`. Set `KERNELX_VALIDATION_LOG` and `KERNELX_APT_SIMULATION_LOG` to save new logs without replacing the default historical paths.

**ISO generation requires separate explicit approval.** After approval, the exact command is `sudo ./build/build-iso.sh --generate`. It requires at least 20 GiB free disk, a Debian 13 ARM64 host, and working Debian mirrors. The script enforces `MemTotal >= 4 * 1024 * 1024` KiB (4 GiB of Linux-visible RAM, not 4 decimal GB). The current guest exposes 4,007,372 KiB (3.82 GiB), so a nominal 4096 MiB UTM setting does not pass. Based on the observed 182.6 MiB gap, 4352 MiB is the smallest sensible UTM setting to try; recheck `/proc/meminfo` after restart. The Mac host has 8 GB physical memory, so use that setting only if macOS has headroom and close memory-heavy applications. Do not allocate 6 GiB by default. This threshold is a conservative project guard; no actual build benchmark has established that it is necessary or sufficient. Expected result: `output/KernelX-OS-1.0.0-arm64.iso`. The script refuses to overwrite an existing image and writes a build log. Do not invoke the generation command until approved.

After a real image exists, use `build/validate-iso.sh output/KernelX-OS-1.0.0-arm64.iso` and test boot in UTM/hardware. `build/create-checksum.sh` prepares a SHA-256 sidecar; `build/verify-checksum.sh` checks a supplied checksum. Neither checksum generation nor image verification is run against a nonexistent ISO.
