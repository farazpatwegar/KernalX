# Dependencies

Build-host packages are separate from target-system packages. `scripts/install-build-dependencies.sh` checks dpkg state and installs only missing host dependencies; it requires root/sudo and Debian mirror access when installation is needed. `config/package-lists/build-host.list` is a host reference list and is not part of the ISO target package lists.

The Phase 3 dependency log is `logs/phase3-install.log`. The live dependency check passes for the listed host tools. Debian 13 ARM64 package candidate checks are repeated in `scripts/validate-prebuild.sh` for all direct target packages.

Optional target environments live in individual manifests under `config/dev-profiles/`. `kernelx-dev` checks current Debian 13 ARM64 candidates and installs only the user-selected profile after confirmation. The base target lists do not include language SDKs, compilers, container runtimes, Android SDK, or advanced developer utilities. `developer.list` and `mobile.list` are intentionally empty notes.

The Trixie ARM64 indexes resolved all 16 developer profiles during the latest Phase 4 acceptance run. Android Studio and emulator images are excluded. No optional developer packages are installed automatically.
