"""Shared, GUI-free helpers for KernelX tools: system facts, projects and templates."""
import os
import pathlib
import re
import shutil
import socket
import subprocess

PROJECTS = pathlib.Path(os.environ.get("KERNELX_PROJECTS") or pathlib.Path.home() / "Projects")
WALLPAPERS = pathlib.Path(os.environ.get("KERNELX_WALLPAPERS") or "/usr/share/backgrounds/kernelx")
NAME_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_-]{0,63}$")

README = "# {name}\n\n```sh\n{run}\n```\n"
TEMPLATES = {
    "python": {"label": "Python", "run": "python3 main.py", "ignore": "__pycache__/\n.venv/\n",
               "files": {"main.py": 'def main() -> None:\n    print("Hello from {name}")\n\n\nif __name__ == "__main__":\n    main()\n'}},
    "node": {"label": "Node.js", "run": "npm start", "ignore": "node_modules/\n.env\n",
             "files": {"package.json": '{{\n  "name": "{slug}",\n  "version": "0.1.0",\n  "private": true,\n  "type": "module",\n  "scripts": {{ "start": "node index.js" }}\n}}\n',
                       "index.js": 'console.log("Hello from {name}");\n'}},
    "web": {"label": "Static website", "run": "python3 -m http.server 8000", "ignore": ".DS_Store\n",
            "files": {"index.html": '<!doctype html>\n<html lang="en">\n<head>\n  <meta charset="utf-8">\n  <meta name="viewport" content="width=device-width, initial-scale=1">\n  <title>{name}</title>\n  <link rel="stylesheet" href="style.css">\n</head>\n<body>\n  <h1>{name}</h1>\n  <script src="app.js"></script>\n</body>\n</html>\n',
                      "style.css": "body {{\n  font-family: system-ui, sans-serif;\n  margin: 4rem auto;\n  max-width: 40rem;\n}}\n",
                      "app.js": 'console.log("{name} is running");\n'}},
    "c": {"label": "C", "run": "make run", "ignore": "app\n*.o\n",
          "files": {"main.c": '#include <stdio.h>\n\nint main(void)\n{{\n    puts("Hello from {name}");\n    return 0;\n}}\n',
                    "Makefile": "CFLAGS ?= -Wall -Wextra -O2\n\napp: main.c\n\t$(CC) $(CFLAGS) -o $@ $<\n\nrun: app\n\t./app\n\nclean:\n\trm -f app\n"}},
    "go": {"label": "Go", "run": "go run .", "ignore": "bin/\n",
           "files": {"go.mod": "module {slug}\n\ngo 1.24\n",
                     "main.go": 'package main\n\nimport "fmt"\n\nfunc main() {{\n\tfmt.Println("Hello from {name}")\n}}\n'}},
    "rust": {"label": "Rust", "run": "cargo run", "ignore": "target/\n",
             "files": {"Cargo.toml": '[package]\nname = "{slug}"\nversion = "0.1.0"\nedition = "2021"\n\n[dependencies]\n',
                       "src/main.rs": 'fn main() {{\n    println!("Hello from {name}");\n}}\n'}},
    "shell": {"label": "Shell script", "run": "./main.sh", "ignore": "*.log\n",
              "files": {"main.sh": '#!/usr/bin/env bash\nset -euo pipefail\necho "Hello from {name}"\n'}},
}


def create_project(template, name, base=None):
    """Create a new project folder. Never writes into an existing one."""
    if template not in TEMPLATES:
        raise ValueError(f"Unknown template: {template} (choose from {', '.join(TEMPLATES)})")
    if not NAME_RE.match(name):
        raise ValueError("Use letters, numbers, - or _ (start with a letter or number).")
    target = pathlib.Path(base or PROJECTS) / name
    if target.exists():
        raise ValueError(f"{target} already exists.")
    spec = TEMPLATES[template]
    slug = name.lower().replace("_", "-")
    if template == "rust" and slug[0].isdigit():
        slug = f"app-{slug}"
    files = {path: body.format(name=name, slug=slug) for path, body in spec["files"].items()}
    files["README.md"] = README.format(name=name, run=spec["run"])
    files[".gitignore"] = spec["ignore"]
    for relative, body in files.items():
        path = target / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(body)
        if path.suffix == ".sh":
            path.chmod(0o755)
    if shutil.which("git"):
        subprocess.run(["git", "init", "-q", "-b", "main", str(target)], check=False)
    return target


def git_branch(path):
    try:
        head = (path / ".git" / "HEAD").read_text().strip()
    except OSError:
        return ""
    return head.rsplit("/", 1)[-1] if head.startswith("ref:") else head[:8]


def projects():
    """Project folders, most recently changed first."""
    try:
        found = [p for p in PROJECTS.iterdir() if p.is_dir() and not p.name.startswith(".")]
    except OSError:
        return []
    return sorted(found, key=lambda p: p.stat().st_mtime, reverse=True)


def memory():
    """(used, total) in GiB."""
    info = {}
    with open("/proc/meminfo") as handle:
        for line in handle:
            key, value = line.split(":", 1)
            info[key] = int(value.split()[0])
    total = info["MemTotal"] / 1048576
    return total - info["MemAvailable"] / 1048576, total


def disk(path="/"):
    """(used, total) in GiB."""
    usage = shutil.disk_usage(path)
    return (usage.total - usage.free) / 2**30, usage.total / 2**30


def cpu_times():
    with open("/proc/stat") as handle:
        values = [int(v) for v in handle.readline().split()[1:9]]
    return values[3] + values[4], sum(values)


def cpu_percent(before, after):
    total = after[1] - before[1]
    return 0 if total <= 0 else max(0, min(100, round(100 * (1 - (after[0] - before[0]) / total))))


def ip_address():
    """Address used for outgoing traffic. Connecting UDP sends no packets."""
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as probe:
        try:
            probe.connect(("192.0.2.1", 9))
            return probe.getsockname()[0]
        except OSError:
            return "offline"


def is_live():
    try:
        with open("/proc/cmdline") as handle:
            return "boot=live" in handle.read().split()
    except OSError:
        return False


def os_name():
    try:
        with open("/etc/os-release") as handle:
            for line in handle:
                if line.startswith("PRETTY_NAME="):
                    return line.split("=", 1)[1].strip().strip('"')
    except OSError:
        pass
    return "Linux"


def terminal_command(command=None, cwd=None, title=None, hold=False):
    """argv that opens an Xfce terminal, optionally running a shell command."""
    argv = ["xfce4-terminal", "--disable-server"]
    if title:
        argv.append(f"--title={title}")
    if cwd:
        argv.append(f"--working-directory={cwd}")
    if command:
        inner = f"{command}; echo; read -rp 'Press Enter to close. ' _" if hold else command
        argv += ["-x", "bash", "-c", inner]
    return argv
