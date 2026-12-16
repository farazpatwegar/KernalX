# KernelX Developer Manager

Open **KernelX Developer Manager** from the start menu (`Super+D`) for the graphical window, or run `kernelx-dev` in a terminal. Install and Remove in the window open a terminal running the same CLI, so the same checks and confirmations apply. Remove is enabled only for packages the manager installed. If package lists are missing or over a week old, the manager offers to run `apt-get update`.

`kernelx-dev` keeps the base install small. It is installed as a lightweight shell CLI; language packages are added only on explicit user request.

## Commands

- `kernelx-dev` — open the interactive menu.
- `kernelx-dev list` — list environments and optional tools.
- `kernelx-dev status` — detect profile packages already installed.
- `kernelx-dev install NAME` — check platform, network, free space, package candidates, and APT dependency effects; show the plan and ask before installing.
- `kernelx-dev install php --extensions intl,xml` — add selected, available PHP extensions.
- `kernelx-dev install NAME --dry-run` — validate and simulate without installing.
- `kernelx-dev remove NAME [--dry-run]` — ask before removing that profile's packages. It refuses an APT plan that removes packages outside the manager-owned list.
- `kernelx-dev help` — show usage.

Supported environments: `node`, `python`, `java`, `php`, `cpp`, `rust`, `go`, `react-native`, `android`, `docker`. Optional tools: `terminal-tools`, `editors`, `github-cli`, `podman`, `pipx`, and `pnpm`. The manager supports Debian 13 Trixie ARM64 and checks each profile's Debian package candidate and architecture before presenting an install plan. React Native installs only Node.js/npm; project-local React Native commands and Android prerequisites remain opt-in. Docker uses Debian's `docker.io`; Podman is a separate choice.

Installations use Trixie packages by default. No third-party repository is added. Users run commands in a terminal; privileged APT changes request sudo as needed. Logs are written to `/var/log/kernelx/` when writable, otherwise to the user's XDG state directory under `kernelx/logs/`. The manager avoids reinstalling profiles whose packages are already present, refuses install simulations that remove packages, and refuses profile removal when APT would remove any unrequested package.
