#!/usr/bin/env bash
# Shared safety checks and package operations for the optional KernelX environments.
set -Eeuo pipefail

KX_DEV_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
KX_DEV_ROOT="$(cd -- "$KX_DEV_DIR/../.." && pwd)"
KX_DEV_PROFILE_DIR="$KX_DEV_ROOT/config/dev-profiles"
[[ -d "$KX_DEV_PROFILE_DIR" ]] || KX_DEV_PROFILE_DIR="$KX_DEV_DIR/profiles"
KX_DEV_STATE_DIR="${XDG_STATE_HOME:-${HOME:-/tmp}/.local/state}/kernelx/dev-installed"

kx_dev_help() {
  cat <<'HELP'
Usage:
  kernelx-dev                         Open the interactive menu
  kernelx-dev list                    List available environments
  kernelx-dev status                  Show installed environments
  kernelx-dev repair                  Fix APT sources and interrupted installs
  kernelx-dev install <name> [--dry-run] [--extensions name,name]  (PHP only)
  kernelx-dev remove <name> [--dry-run]
  kernelx-dev help

Environments: node python java php cpp rust go react-native android docker
Optional tools: terminal-tools editors github-cli podman pipx pnpm
Databases: postgresql mariadb redis sqlite
Installations use Debian 13 packages and always ask before changing the system.
HELP
}

kx_dev_names() {
  printf '%s\n' node python java php cpp rust go react-native android docker terminal-tools editors github-cli podman pipx pnpm postgresql mariadb redis sqlite
}

kx_dev_validate_name() {
  local requested="$1" valid
  while IFS= read -r valid; do [[ "$requested" == "$valid" ]] && return 0; done < <(kx_dev_names)
  echo "Unknown development environment: $requested" >&2
  return 2
}

kx_dev_manifest() { printf '%s/%s.list\n' "$KX_DEV_PROFILE_DIR" "$1"; }

kx_dev_read_manifest() {
  local manifest="$1" line
  [[ -r "$manifest" ]] || { echo "Missing package manifest: $manifest" >&2; return 1; }
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%%#*}"
    line="${line//[$'\t\r\n ']/}"
    if [[ -n "$line" ]]; then
      [[ "$line" =~ ^[a-z0-9][a-z0-9+.-]*$ ]] || { echo "Invalid package token in $manifest: $line" >&2; return 1; }
      printf '%s\n' "$line"
    fi
  done < "$manifest"
}

kx_dev_min_disk() {
  local value
  value="$(sed -n 's/^# kernelx-min-disk-mb: *//p' "$(kx_dev_manifest "$1")" | head -n 1)"
  [[ "$value" =~ ^[0-9]+$ ]] || { echo "Invalid disk estimate for profile $1" >&2; return 1; }
  printf '%s' "$value"
}

kx_dev_check_platform() {
  local version architecture
  # shellcheck disable=SC1091
  . /etc/os-release
  version="${VERSION_ID:-unknown}"
  architecture="$(dpkg --print-architecture)"
  [[ ("${ID:-}" == debian || " ${ID_LIKE:-} " == *" debian "*) && "${VERSION_CODENAME:-}" == trixie ]] || {
    echo "Unsupported operating system: Debian 13 is required (found ${PRETTY_NAME:-unknown})." >&2; return 1;
  }
  [[ "$architecture" == arm64 || "$architecture" == amd64 ]] || {
    echo "Unsupported architecture: ARM64 or AMD64 is required (found $architecture)." >&2; return 1;
  }
  printf 'Platform: Debian %s, %s\n' "$version" "$architecture"
}

kx_dev_check_network() {
  getent hosts deb.debian.org >/dev/null 2>&1 || {
    echo 'Network check failed: deb.debian.org does not resolve. Check connectivity and DNS.' >&2; return 1;
  }
  timeout 5 bash -c 'exec 3<>/dev/tcp/deb.debian.org/80' >/dev/null 2>&1 || {
    echo 'Network check failed: deb.debian.org is not reachable on HTTP port 80.' >&2; return 1;
  }
  echo 'Network check: Debian mirror DNS is reachable.'
}

kx_dev_is_live() { grep -qw 'boot=live' /proc/cmdline 2>/dev/null; }

kx_dev_required_mb() {
  # Download plus unpacked size as APT reports it, with a 200 MiB margin.
  LC_ALL=C apt-get --assume-no -o Debug::NoLocking=1 install --no-install-recommends "$@" 2>/dev/null | awk '
    function mb(n,u) { gsub(",","",n); return u=="GB" ? n*1024 : u=="MB" ? n : u=="kB" ? n/1024 : n/1048576 }
    /^Need to get/ { split($4,p,"/"); u=$5; sub("/.*","",u); total+=mb(p[1],u) }
    /^After this operation/ && /used/ { total+=mb($4,$5) }
    END { printf "%d", total+200 }'
}

kx_dev_check_disk() {
  local required available
  required="$(kx_dev_required_mb "$@" || true)"
  [[ "$required" =~ ^[0-9]+$ ]] || required=500
  available="$(df -Pm / | awk 'NR==2 {print $4}')"
  [[ "$available" =~ ^[0-9]+$ ]] || { echo 'Unable to determine free disk space.' >&2; return 1; }
  printf 'Disk space: %s MiB free, about %s MiB needed.\n' "$available" "$required"
  if kx_dev_is_live; then echo 'Live session: software is kept in RAM and lost on reboot. Install KernelX to keep it.'; fi
  (( available >= required )) && return 0
  echo "Insufficient disk space (need about ${required} MiB)." >&2
  if kx_dev_is_live; then echo 'Give the VM more RAM, or install KernelX to disk first.' >&2; fi
  return 1
}

kx_dev_has_debian_source() {
  apt-get indextargets --format '$(URI)' 'Created-By: Packages' 2>/dev/null | grep -Eq '^(https?|mirror\+file|tor\+https?):.*/dists/trixie/main/'
}

kx_dev_root() {
  if (( EUID == 0 )); then "$@"
  elif command -v sudo >/dev/null 2>&1 && sudo -v; then sudo "$@"
  elif command -v pkexec >/dev/null 2>&1; then pkexec "$@"
  else echo 'Administrator access is required.' >&2; return 1; fi
}

# The installer can leave only a cdrom entry behind, which makes every install fail.
kx_dev_ensure_sources() {
  local etc="${KX_DEV_APT_ETC:-/etc/apt}"
  if [[ -f "$etc/sources.list" ]] && grep -q '^deb cdrom:' "$etc/sources.list"; then
    echo 'Found an installation-media APT entry; disabling it.'
    kx_dev_root sed -i 's/^deb cdrom:/# &/' "$etc/sources.list"
  fi
  kx_dev_has_debian_source && return 0
  echo 'No Debian 13 online repository is configured.'
  kx_dev_confirm 'Add the official Debian 13 repositories?' || { echo 'Cannot install without a repository.' >&2; return 1; }
  printf '%s\n' \
    'Types: deb' 'URIs: http://deb.debian.org/debian' 'Suites: trixie trixie-updates' \
    'Components: main contrib non-free-firmware' 'Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg' '' \
    'Types: deb' 'URIs: http://security.debian.org/debian-security' 'Suites: trixie-security' \
    'Components: main contrib non-free-firmware' 'Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg' \
    | kx_dev_root tee "$etc/sources.list.d/kernelx-debian.sources" >/dev/null
  kx_dev_root apt-get update
}

kx_dev_repair() {
  echo 'Repairing the package system...'
  kx_dev_root dpkg --configure -a
  kx_dev_ensure_sources
  kx_dev_root apt-get update || { echo 'Update failed. Check the network, and that the date and time are correct.' >&2; return 1; }
  kx_dev_root apt-get -o DPkg::Lock::Timeout=120 -f install
  echo 'Repair finished.'
}

kx_dev_package_installed() {
  [[ "$(dpkg-query -W -f='${db:Status-Abbrev}' "$1" 2>/dev/null || true)" == ii* ]]
}

kx_dev_lists_state() {
  local dir="${KX_DEV_APT_LISTS:-/var/lib/apt/lists}"
  if ! compgen -G "$dir/*_Packages*" >/dev/null; then echo missing
  elif [[ -z "$(find "$dir" -maxdepth 1 -name '*_Packages*' -mtime -7 -print -quit)" ]]; then echo stale
  else echo fresh; fi
}

kx_dev_refresh_lists() {
  local state prefix
  state="$(kx_dev_lists_state)"
  [[ "$state" != fresh ]] || return 0
  echo "APT package lists are $state."
  if kx_dev_confirm 'Download the latest package lists now (apt-get update)?'; then
    prefix="$(kx_dev_apt_prefix)"
    # shellcheck disable=SC2086
    $prefix update || { echo 'apt-get update failed. Check the network and APT sources.' >&2; return 1; }
  elif [[ "$state" == missing ]]; then
    echo 'Cannot install without package lists.' >&2; return 1
  fi
}

kx_dev_check_packages() {
  local package candidate arch_line
  for package in "$@"; do
    candidate="$(apt-cache policy "$package" | awk '/Candidate:/ {print $2; exit}')"
    [[ -n "$candidate" && "$candidate" != '(none)' ]] || {
      echo "No Debian 13 package candidate is available for: $package" >&2; return 1;
    }
    arch_line="$(apt-cache show "$package=$candidate" 2>/dev/null | awk '/^Architecture:/ {print $2; exit}')"
    [[ "$arch_line" == "$(dpkg --print-architecture)" || "$arch_line" == all ]] || {
      echo "Package $package candidate $candidate is not available for this computer (architecture: ${arch_line:-unknown})." >&2; return 1;
    }
    printf 'Available: %s %s (%s)\n' "$package" "$candidate" "$arch_line"
  done
}

kx_dev_log_path() {
  local log_dir
  if [[ -d /var/log/kernelx && -w /var/log/kernelx ]]; then log_dir=/var/log/kernelx
  else log_dir="${XDG_STATE_HOME:-${HOME:-/tmp}/.local/state}/kernelx/logs"; fi
  mkdir -p "$log_dir"
  printf '%s/kernelx-dev-%s-%s.log\n' "$log_dir" "$1" "$(date +%Y%m%d-%H%M%S)"
}

kx_dev_confirm() {
  local prompt="$1" answer
  [[ -r /dev/tty ]] || { echo 'A terminal is required to confirm system changes.' >&2; return 1; }
  printf '%s [y/N] ' "$prompt"
  IFS= read -r answer < /dev/tty || answer=n
  [[ "$answer" == y || "$answer" == Y || "$answer" == yes || "$answer" == YES ]]
}

kx_dev_apt_prefix() {
  if (( EUID == 0 )); then printf 'apt-get'
  elif command -v sudo >/dev/null 2>&1 && sudo -v; then printf 'sudo apt-get'
  elif command -v pkexec >/dev/null 2>&1; then printf 'pkexec apt-get'
  else echo 'Installation requires root or sudo.' >&2; return 1; fi
}

kx_dev_simulate() {
  local action="$1" output line removal package found
  shift
  if [[ "$action" == install ]]; then
    output="$(apt-get -s install --no-install-recommends "$@" 2>&1)" || { printf '%s\n' "$output" >&2; return 1; }
  else
    output="$(apt-get -s remove "$@" 2>&1)" || { printf '%s\n' "$output" >&2; return 1; }
  fi
  printf '%s\n' "$output"
  if [[ "$action" == install ]] && grep -Eq '^Remv ' <<< "$output"; then
    echo 'APT would remove installed packages to satisfy this profile; refusing the installation.' >&2; return 1
  fi
  if [[ "$action" == remove ]]; then
    local -a unexpected_removals=()
    while IFS= read -r line; do
      [[ "$line" =~ ^Remv[[:space:]]+([^[:space:]]+) ]] || continue
      removal="${BASH_REMATCH[1]%%:*}"
      found=0
      for package in "$@"; do
        if [[ "${package%%:*}" == "$removal" ]]; then found=1; break; fi
      done
      (( found == 1 )) || unexpected_removals+=("$removal")
    done <<< "$output"
    if ((${#unexpected_removals[@]})); then
      printf 'APT would also remove unrequested packages: %s\n' "${unexpected_removals[*]}" >&2
      echo 'Refusing the removal; review the dependency changes and resolve them manually.' >&2
      return 1
    fi
  fi
}

kx_dev_profile_installed() {
  local profile="$1" package any=0
  while IFS= read -r package; do
    kx_dev_package_installed "$package" || return 1
    any=1
  done < <(kx_dev_read_manifest "$(kx_dev_manifest "$profile")")
  (( any == 1 ))
}

kx_dev_verify_profile() {
  local profile="$1" command
  local -a commands=()
  case "$profile" in
    node|react-native) commands=(node npm);;
    python) commands=(python3 pip3);;
    java) commands=(java mvn gradle);;
    php) commands=(php composer);;
    cpp) commands=(gcc g++ make cmake ninja gdb pkg-config);;
    rust) commands=(rustc cargo);;
    go) commands=(go);;
    android) commands=(adb fastboot);;
    docker) commands=(docker);;
    terminal-tools) commands=(tmux fzf rg jq btop htop batcat ncdu);;
    editors) commands=(nvim vim);;
    github-cli) commands=(gh);;
    podman) commands=(podman);;
    pipx) commands=(pipx);;
    pnpm) commands=(corepack);;
    postgresql) commands=(psql);;
    mariadb) commands=(mariadb);;
    redis) commands=(redis-cli);;
    sqlite) commands=(sqlite3);;
  esac
  for command in "${commands[@]}"; do
    command -v "$command" >/dev/null 2>&1 || { echo "Verification failed: expected command '$command' is not on PATH." >&2; return 1; }
    printf 'Verified command: %s\n' "$command"
    case "$command" in
      node|npm|python3|pip3|java|mvn|gradle|php|composer|gcc|g++|make|cmake|ninja|gdb|pkg-config|rustc|cargo|go|adb|fastboot|docker|tmux|fzf|rg|jq|btop|htop|bat|batcat|ncdu|nvim|vim|gh|podman|pipx|corepack)
        "$command" --version 2>&1 | head -n 1 || true;;
    esac
  done
}

kx_dev_describe() {
  case "$1" in
    node) echo 'Node.js and npm';; python) echo 'Python, pip, and venv';; java) echo 'OpenJDK, Maven, and Gradle';;
    php) echo 'PHP CLI and Composer';; cpp) echo 'C/C++ compiler and build tools';; rust) echo 'Rust and Cargo';;
    go) echo 'Go toolchain';; react-native) echo 'Node.js base; project-local CLI';; android) echo 'Debian Android SDK and platform tools';;
    docker) echo 'Docker Engine from Debian';; terminal-tools) echo 'tmux, fzf, ripgrep, jq, btop and more';; editors) echo 'Neovim and Vim';;
    github-cli) echo 'GitHub CLI';; podman) echo 'Alternative container runtime';; pipx) echo 'Python app installer';; pnpm) echo 'Corepack, pnpm on demand';; postgresql) echo 'PostgreSQL database server';;
    mariadb) echo 'MariaDB (MySQL compatible) server';; redis) echo 'Redis in-memory store';; sqlite) echo 'SQLite command-line database';;
  esac
}

kx_dev_list() {
  local name
  printf '%-20s %s\n' ENVIRONMENT PURPOSE
  while IFS= read -r name; do printf '%-20s %s\n' "$name" "$(kx_dev_describe "$name")"; done < <(kx_dev_names)
}

kx_dev_status() {
  local profile state
  printf '%-16s %s\n' ENVIRONMENT STATUS
  while IFS= read -r profile; do
    if kx_dev_profile_installed "$profile"; then
      if [[ "$profile" == react-native ]]; then state='ready (project-local CLI)'; else state=installed; fi
    else state=not-installed; fi
    printf '%-16s %s\n' "$profile" "$state"
  done < <(kx_dev_names)
}

kx_dev_post_install() {
  local user="${SUDO_USER:-${USER:-$(id -un)}}" sudo_cmd=''
  (( EUID == 0 )) || sudo_cmd=sudo
  case "$1" in
    docker)
      $sudo_cmd systemctl enable --now docker || echo 'Start Docker manually: sudo systemctl start docker'
      if [[ "$user" != root ]] && kx_dev_confirm "Let $user run docker without sudo? (the docker group is root-equivalent)"; then
        $sudo_cmd usermod -aG docker "$user" && echo 'Log out and back in to apply.'
      fi ;;
    pipx) pipx ensurepath || true ;;
    android) echo 'For USB debugging, enable it on the phone, then run: adb devices' ;;
    python) echo 'Use a virtual environment: python3 -m venv .venv && . .venv/bin/activate' ;;
    pnpm) echo 'Run: corepack pnpm --version' ;;
  esac
}

kx_dev_install() {
  local profile="$1" dry_run=0 package log_file command_line extension extension_list=''
  shift
  while (($#)); do
    case "$1" in
      --dry-run) dry_run=1; shift;;
      --extensions)
        [[ "$profile" == php && $# -ge 2 && -n "$2" ]] || { echo '--extensions requires a comma-separated list and is supported only for php.' >&2; return 2; }
        extension_list="$2"; shift 2;;
      *) echo "Unknown install option: $1" >&2; return 2;;
    esac
  done
  kx_dev_validate_name "$profile"
  log_file="$(kx_dev_log_path "$profile")"
  exec > >(tee -a "$log_file") 2>&1
  echo "KernelX Developer Manager install: $profile ($(date -Is))"
  kx_dev_check_platform
  local -a all_packages=() missing=() record=()
  mapfile -t all_packages < <(kx_dev_read_manifest "$(kx_dev_manifest "$profile")")
  ((${#all_packages[@]})) || { echo "Profile $profile has no packages." >&2; return 1; }
  if [[ -n "$extension_list" ]]; then
    IFS=',' read -r -a extensions <<< "$extension_list"
    for extension in "${extensions[@]}"; do
      [[ "$extension" =~ ^[a-z0-9][a-z0-9+.-]*$ ]] || { echo "Invalid PHP extension name: $extension" >&2; return 2; }
      all_packages+=("php-$extension")
    done
  fi
  for package in "${all_packages[@]}"; do
    if ! kx_dev_package_installed "$package"; then missing+=("$package"); record+=("$package"); fi
  done
  if [[ "$profile" == docker ]] && { kx_dev_package_installed podman || command -v podman >/dev/null 2>&1; }; then
    echo 'Podman is already installed. Remove it explicitly or keep it; KernelX will not install Docker alongside it.' >&2; return 1
  fi
  if [[ "$profile" == podman ]] && { kx_dev_package_installed docker.io || command -v docker >/dev/null 2>&1; }; then
    echo 'Docker is already installed. KernelX will not install Podman alongside it.' >&2; return 1
  fi
  if ((${#missing[@]} == 0)); then
    if [[ "$profile" == react-native ]]; then
      echo 'Node.js prerequisites are already installed; React Native CLI is ready per project.'
      echo 'Use npx @react-native-community/cli@latest init MyApp to create a project.'
    else echo "The $profile environment is already installed; nothing to do."; fi
    return 0
  fi
  kx_dev_check_network || echo 'Continuing: APT may still work through a proxy or another mirror.'
  kx_dev_ensure_sources
  kx_dev_refresh_lists
  kx_dev_check_packages "${missing[@]}"
  printf 'Selected environment: %s\nPackages to install: %s\n' "$profile" "${missing[*]}"
  kx_dev_simulate install "${missing[@]}"
  kx_dev_check_disk "${missing[@]}"
  if (( dry_run )); then echo 'Dry run complete; no packages were installed.'; return 0; fi
  kx_dev_confirm "Install only the $profile environment?" || { echo 'Cancelled; no packages were installed.'; return 0; }
  command_line="$(kx_dev_apt_prefix)"
  echo "Install log: $log_file"
  # Word splitting is intentional for the fixed privilege prefix; package names are manifest tokens.
  # shellcheck disable=SC2086
  if ! $command_line -y -o DPkg::Lock::Timeout=120 install --no-install-recommends "${missing[@]}" &&
     ! { echo 'Refreshing package lists and retrying once...'; $command_line update &&
         $command_line -y -o DPkg::Lock::Timeout=120 install --no-install-recommends "${missing[@]}"; }; then
    echo "APT failed while installing $profile. Review $log_file." >&2; return 1
  fi
  for package in "${missing[@]}"; do
    kx_dev_package_installed "$package" || { echo "Installation verification failed: $package is not installed." >&2; return 1; }
  done
  kx_dev_verify_profile "$profile" || { echo "Command verification failed for $profile. Review $log_file." >&2; return 1; }
  mkdir -p "$KX_DEV_STATE_DIR"
  local state_file="$KX_DEV_STATE_DIR/$profile.list"
  touch "$state_file"
  for package in "${record[@]}"; do grep -Fxq "$package" "$state_file" || printf '%s\n' "$package" >> "$state_file"; done
  echo "The $profile environment is installed and verified."
  kx_dev_post_install "$profile"
  if [[ "$profile" == react-native ]]; then
    echo 'React Native CLI is project-local. Run: npx @react-native-community/cli@latest init MyApp'
  fi
}

kx_dev_remove() {
  local profile="$1" dry_run=0 state_file log_file command_line package other
  shift
  while (($#)); do
    case "$1" in --dry-run) dry_run=1; shift;; *) echo "Unknown remove option: $1" >&2; return 2;; esac
  done
  kx_dev_validate_name "$profile"
  log_file="$(kx_dev_log_path "remove-$profile")"
  exec > >(tee -a "$log_file") 2>&1
  echo "KernelX Developer Manager remove: $profile ($(date -Is))"
  state_file="$KX_DEV_STATE_DIR/$profile.list"
  [[ -s "$state_file" ]] || { echo "No manager-owned packages are recorded for $profile; refusing to remove manually installed software." >&2; return 1; }
  local -a remove_packages=() installed_to_remove=()
  mapfile -t remove_packages < "$state_file"
  while IFS= read -r other; do
    [[ "$other" == "$profile" ]] && continue
    if [[ -s "$KX_DEV_STATE_DIR/$other.list" ]]; then
      local other_package
      while IFS= read -r other_package; do
        for package in "${remove_packages[@]}"; do
          if [[ "$package" == "$other_package" ]]; then
            echo "Cannot remove $profile: installed $other environment also uses $package." >&2; return 1
          fi
        done
      done < <(kx_dev_read_manifest "$(kx_dev_manifest "$other")")
    fi
  done < <(kx_dev_names)
  for package in "${remove_packages[@]}"; do kx_dev_package_installed "$package" && installed_to_remove+=("$package"); done
  if ((${#installed_to_remove[@]} == 0)); then echo "No recorded $profile packages remain installed."; return 0; fi
  kx_dev_check_platform
  kx_dev_simulate remove "${installed_to_remove[@]}"
  if (( dry_run )); then echo 'Dry run complete; no packages were removed.'; return 0; fi
  kx_dev_confirm "Remove only manager-owned $profile packages: ${installed_to_remove[*]}?" || { echo 'Cancelled; no packages were removed.'; return 0; }
  command_line="$(kx_dev_apt_prefix)"
  echo "Removal log: $log_file"
  # shellcheck disable=SC2086
  $command_line remove "${installed_to_remove[@]}"
  rm -f "$state_file"
  echo "Removed manager-owned packages for $profile; dependencies were left in place."
}

kx_dev_menu() {
  local choice name action i number
  local -a names=()
  [[ -t 0 && -r /dev/tty ]] || { kx_dev_help; return 2; }
  mapfile -t names < <(kx_dev_names)
  while true; do
    printf '\n\033[1;36mKernelX Developer Manager\033[0m\n\n'
    for i in "${!names[@]}"; do
      name="${names[i]}"; action=' '
      kx_dev_profile_installed "$name" && action='*'
      printf '%3d. [%s] %-16s %s\n' "$((i + 1))" "$action" "$name" "$(kx_dev_describe "$name")"
    done
    printf '\n[*] installed   number = install, r<number> = remove, f = fix installs, q = quit\nSelect: ' > /dev/tty
    IFS= read -r choice < /dev/tty || return 0
    action=install
    [[ "$choice" == r* ]] && { action=remove; choice="${choice#r}"; }
    [[ "$choice" == q ]] && return 0
    [[ "$choice" == f ]] && { bash "$KX_DEV_DIR/kernelx-dev" repair || true; continue; }
    number=0
    [[ "$choice" =~ ^[0-9]{1,3}$ ]] && number=$((10#$choice))
    if (( number < 1 || number > ${#names[@]} )); then echo "Choose 1 to ${#names[@]}, r<number> or q."; continue; fi
    bash "$KX_DEV_DIR/kernelx-dev" "$action" "${names[number - 1]}" || echo "The $action did not finish; see the messages above."
  done
}
