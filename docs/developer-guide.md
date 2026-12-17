# Developer tools

For complete usage details, see [KernelX Hub environments](developer-manager.md) and [Optional Environments](optional-environments.md).

The KernelX base image includes `kernelx-dev`, a small Bash command-line manager. It does not include language toolchains. Every environment is an opt-in Debian 13 ARM64 package profile.

Run `kernelx-dev` for the interactive menu, or use direct commands:

```sh
kernelx-dev list
kernelx-dev status
kernelx-dev install node
kernelx-dev install python --dry-run
kernelx-dev install php --extensions curl,mbstring
kernelx-dev remove node
kernelx-dev help
```

Supported environments: `node`, `python`, `java`, `php`, `cpp`, `rust`, `go`, `react-native`, `android`, and `docker`. Optional advanced profiles are `terminal-tools`, `editors`, `github-cli`, `podman`, `pipx`, and `pnpm`.

Before installing, the manager checks Debian version, ARM64 architecture, Debian mirror connectivity, free space, package candidates, and package architecture. It shows an APT simulation and asks before making changes. `--dry-run` stops after the simulation. Each profile uses only its own manifest, installs missing packages only, and logs the operation under `/var/log/kernelx/` when writable or `~/.local/state/kernelx/logs/` otherwise. PHP extensions are optional; request Debian extension package names without the `php-` prefix as a comma-separated list.

The manager records which direct packages it installed. `kernelx-dev remove <name>` asks before removing only those recorded packages, refuses to remove software installed outside the manager, and refuses an APT plan that would also remove unrequested packages. It blocks installing Docker and Podman together through the manager.

React Native uses Debian Node.js/npm, then a project-local CLI so projects can choose their own version:

```sh
npx @react-native-community/cli@latest init MyApp
```

Android is a separate opt-in profile. Debian's SDK profile supplies packaged SDK/build/platform tools, ADB, and Fastboot. Android Studio and emulator images are not installed. Package changes in a live session may not persist after reboot unless persistence is configured.
