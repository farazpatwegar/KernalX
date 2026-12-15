# Optional development environments

Run `kernelx-dev` and select only the tools you need, or use a direct command such as `kernelx-dev install python`. Each profile is an independent plain-text package manifest in `config/dev-profiles/`; the manager shares package checks and confirmation logic and does not install environments while the OS is being built.

| Command | Debian profile contents |
| --- | --- |
| `install node` | Node.js and npm |
| `install python` | Python 3, pip, venv |
| `install java` | OpenJDK 21, Maven, Gradle |
| `install php` | PHP CLI, Composer; extensions on request |
| `install cpp` | build-essential, pkg-config, CMake, Ninja, GDB |
| `install rust` | rustc, Cargo |
| `install go` | Go compiler/toolchain |
| `install react-native` | Node.js/npm only; Android tooling remains separate |
| `install android` | Debian Android SDK/platform tools, ADB, Fastboot when available for ARM64 |
| `install docker` | Debian Docker Engine package only |

Advanced profiles (editors, GitHub CLI, Podman, pnpm, pipx, terminal utilities) also remain separate. Package availability can change with Debian updates; `kernelx-dev` checks the live package index before each operation. Review the displayed APT transaction before confirming. The project does not promise Android emulator performance on ARM64 virtual machines.
