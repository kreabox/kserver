<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo.png">
    <img src="assets/logo.png" alt="Kreabox Server" width="220" />
  </picture>
</p>

<h1 align="center">Kreabox Server</h1>

<p align="center">
  <strong>A dynamic, containerized local development environment powered by Docker &amp; Traefik.</strong><br>
  Run multiple projects across Node.js, PHP, Golang, Spring, and Python — concurrently, with automatic <code>*.local</code> domain routing.
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License: MIT"></a>
  <a href="https://www.docker.com/"><img src="https://img.shields.io/badge/docker-%230db7ed.svg?style=flat&logo=docker&logoColor=white" alt="Docker"></a>
  <a href="https://traefik.io/"><img src="https://img.shields.io/badge/traefik-v2.11-24a1c1.svg?style=flat&logo=traefikproxy&logoColor=white" alt="Traefik v2.11"></a>
  <a href="https://www.gnu.org/software/bash/"><img src="https://img.shields.io/badge/bash-%3E=4-4EAA25.svg?style=flat&logo=gnu-bash&logoColor=white" alt="Bash >=4"></a>
  <a href="https://stedolan.github.io/jq/"><img src="https://img.shields.io/badge/jq-1.6+-c40d11.svg" alt="jq 1.6+"></a>
  <img src="https://img.shields.io/badge/platform-macOS%20%7C%20Linux%20%7C%20WSL2-lightgrey.svg" alt="Platform">
</p>

<p align="center">
  <a href="#-features">Features</a> &bull;
  <a href="#-quick-start">Quick Start</a> &bull;
  <a href="#-cli-usage">CLI</a> &bull;
  <a href="#-interactive-tui">TUI</a> &bull;
  <a href="docs/">Documentation</a> &bull;
  <a href="#-contributing">Contributing</a> &bull;
  <a href="#-license">License</a>
</p>

---

## ✨ Features

| Category | Capability |
| :--- | :--- |
| **Multi-Language Engines** | Pre-configured Docker images for **Node.js 20**, **PHP 8.2**, **Golang 1.22**, **Spring 21 (Temurin)**, **Python 3.11**. |
| **Framework Aware** | Native templates for NestJS, Next.js, Vite, Express, Laravel, Slim, CodeIgniter, Gin, net/http, Django, Flask, FastAPI, Spring Boot, Jakarta EE — and easy to add more. |
| **Auto Routing** | Traefik v2.11 reverse proxy routes every `*.local` domain to the right container automatically via Docker labels. |
| **Per-Project Containers** | Each project gets its own isolated container with bind-mounted source code. |
| **Hot Reload Ready** | `nodemon` (Node), `air` (Golang), `apache2-foreground` (PHP), `mvn spring-boot:run` (Spring), `python -m` reload (Python) baked into engine images. |
| **Local DNS Sync** | One command rewrites `/etc/hosts` to map all active domains to `127.0.0.1` — idempotent and self-cleaning. |
| **Engine Toggle** | Switch entire languages on/off without touching individual projects. |
| **Dual Interface** | Elegant **Interactive TUI** with live status, or fast **headless CLI** for scripts and CI. |
| **IDE & Browser Integration** | Open any project in VS Code, Cursor, PhpStorm, WebStorm, GoLand, PyCharm, IntelliJ — or just hit it in the default browser. |
| **CLI In-Container** | Drop into a shell inside a project's container with framework-aware hints. |
| **Persistent Dependency Caches** | `node_modules`, `vendor`, `pip`, `m2`, `gradle`, `go/pkg/mod` survive container rebuilds via named volumes. |
| **Crash-Safe State** | JSON-driven (`services/config.json`) — edit it directly, run `kserver reload`, and Docker state is reconciled. |

## 📦 Prerequisites

| Tool | Why | Install |
| :--- | :--- | :--- |
| **Docker** + **Docker Compose** v2 | Runs the engine containers & Traefik | [docs.docker.com](https://docs.docker.com/get-docker/) |
| **jq** | JSON processor used by `kserver` | `brew install jq` / `sudo apt install jq` |
| **bash** ≥ 4 | Runs the `kserver` manager | Pre-installed on macOS / most Linux |
| **sudo** | Required to patch `/etc/hosts` | Pre-installed on Unix systems |

> Traefik, engines, and project dependencies are pulled automatically — no manual image management needed.

## 🚀 Quick Start

```bash
git clone <your-fork-url> kreabox-server
cd kreabox-server
chmod +x kserver

./kserver
```

You'll land in the **Interactive TUI**. From there:

1. Press **6** → **Tambah Project** to scaffold a new project.
2. Pick engine (e.g. `php`), framework (e.g. `Laravel`), domain (e.g. `blog.local`), folder, and port.
3. Press **1** → **Jalankan Environment** to start the Traefik proxy + your container.
4. Visit `http://blog.local` — done.

Want a headless flow? See the [CLI Reference](docs/cli-reference.md).

## 💻 CLI Usage

`kserver` is both a TUI and a CLI. Run it without arguments for TUI mode, or pass a subcommand for scripting:

| Command | Description | Example |
| :--- | :--- | :--- |
| `start` | Start the Docker environment (Traefik + all active projects) | `./kserver start` |
| `stop` | Stop the Docker environment | `./kserver stop` |
| `reload` | Regenerate `docker-compose.yml` and reapply | `./kserver reload` |
| `generate` | Generate `docker-compose.yml` without running Docker | `./kserver generate` |
| `sync` | Sync active domains to `/etc/hosts` | `./kserver sync` |
| `list` | List all projects (active + inactive) with engine state | `./kserver list` |
| `detail` | Show full info for a project | `./kserver detail blog.local` |
| `add` | Add a new project (scaffolds code + config) | `./kserver add blog.local php blog 80 laravel` |
| `toggle` | Toggle a project's active state | `./kserver toggle blog.local` |
| `delete` | Delete a project (optionally remove source folder) | `./kserver delete blog.local --rm-folder` |
| `cli` | Open a shell in the project's container | `./kserver cli blog.local` |
| `cli` | Run a one-off command inside the project | `./kserver cli blog.local composer require pestphp/pest` |
| `ide` | Open project in an installed IDE | `./kserver ide blog.local` |
| `browse` | Open project in the default browser | `./kserver browse blog.local` |
| `logs` | Tail live logs for a project | `./kserver logs blog.local` |
| `engine list` | List engines and their state | `./kserver engine list` |
| `engine toggle <name>` | Enable/disable an entire engine | `./kserver engine toggle golang` |
| `engine start <name>` | Start an engine and its projects | `./kserver engine start spring` |
| `engine stop <name>` | Stop an engine's projects | `./kserver engine stop python` |
| `ide list` | List detected IDEs | `./kserver ide list` |
| `help` | Show built-in help | `./kserver help` |

## 🖥 Interactive TUI

Launched automatically when you run `./kserver` with no arguments. The TUI groups actions into:

- **Environment** — Start / Stop / Reload the Docker stack.
- **Project** — List, detail, add, toggle, delete.
- **Project Actions** — Open CLI, IDE, Browser, view live logs.
- **System Tools** — Sync `/etc/hosts`, manage engines, quit.

The main screen shows live counts (active projects, runnable projects, installed IDEs, browser launchers) and per-engine distribution. See the [TUI Guide](docs/tui-guide.md) for screenshots and key-by-key walkthroughs.

## 🧱 Directory Structure

```text
kreabox-server/
├── assets/                      # Branding assets
│   ├── logo.png                 # Primary logo (used in README)
│   ├── logo.txt                 # Sixel/ANSI logo for terminal
│   ├── logo.ansi                # ANSI color logo
│   └── css/                     # TUI styling source
├── engines/                     # Base Dockerfiles + project generators
│   ├── node/                    # Node.js 20 + nodemon
│   ├── php/                     # PHP 8.2 Apache + Composer
│   ├── golang/                  # Go 1.22 + Air
│   ├── spring/                  # Temurin 21 + Maven + Gradle
│   ├── python/                  # Python 3.11
│   ├── generators/              # Per-framework project scaffolding scripts
│   ├── config.json              # Mirror of services/config.json (active engine states)
│   └── frameworks.json          # Framework catalog (default port, start command, …)
├── services/                    # Routing state & dynamic Traefik config
│   ├── config.json              # Source of truth: engines + projects
│   └── traefix/
│       └── dynamic.yml          # Legacy dynamic file provider (generated)
├── www_workdir/                 # Your source code lives here (gitignored)
│   ├── node/<project>/
│   ├── php/<project>/
│   ├── python/<project>/
│   ├── golang/<project>/
│   └── spring/<project>/
├── docs/                        # Full documentation (you are here ↗)
├── docker-compose.yml           # Auto-generated by `kserver generate`
├── kserver                      # The CLI/TUI management tool (bash, 2400+ LOC)
├── LICENSE                      # MIT
└── README.md                    # You are reading this
```

## 🛠 How It Works Under The Hood

1. **State of truth**: `services/config.json` stores which engines are active and which projects exist (`domain`, `workdir`, `engine`, `framework`, `start_command`, `local_port`, `active`).
2. **Compose synthesis**: `./kserver generate` reads that JSON and writes a fresh `docker-compose.yml` with:
   - One `reverse-proxy` service (Traefik v2.11) bound to host ports `80` (HTTP) and `8080` (Dashboard).
   - One `app-<domain>` service per active project, built from the matching engine's `Dockerfile`, with bind-mounted source, Traefik labels for host-based routing, and named volumes for dependency caches.
3. **Routing**: Traefik reads Docker labels via the Docker provider and forwards `http://<domain>.local` → container internal port.
4. **DNS**: `./kserver sync` rewrites `/etc/hosts` with a managed block (start/end markers) pointing every active domain at `127.0.0.1`.
5. **Engines**: Toggling an engine rewrites its state in `config.json` and stops/starts only the affected project's containers, leaving other engines untouched.

Read the full architecture walkthrough in [docs/architecture.md](docs/architecture.md).

## 🧩 Adding a Custom Engine or Framework

Kreabox is data-driven. To add a new framework:

1. Append an entry under the matching engine in [`engines/frameworks.json`](engines/frameworks.json) (`id`, `label`, `port`, `start_command`).
2. Optionally drop a generator script at `engines/generators/<engine>/<framework>.sh` to scaffold a custom starter template.

The framework becomes available immediately in the TUI, CLI, and any subsequent `kserver add` invocation. See [docs/extending.md](docs/extending.md) for the full guide.

## 📚 Documentation

Full, structured documentation lives in [`docs/`](docs/). Start at the [Documentation Index](docs/README.md).

| Doc | What's inside |
| :--- | :--- |
| [docs/README.md](docs/README.md) | Documentation index & reading order |
| [docs/getting-started.md](docs/getting-started.md) | First-run walkthrough |
| [docs/architecture.md](docs/architecture.md) | System design, data flow, lifecycle |
| [docs/cli-reference.md](docs/cli-reference.md) | Every CLI flag & subcommand |
| [docs/tui-guide.md](docs/tui-guide.md) | Interactive menu map |
| [docs/engines.md](docs/engines.md) | Engine catalog & images |
| [docs/frameworks.md](docs/frameworks.md) | Framework catalog & templates |
| [docs/routing-dns.md](docs/routing-dns.md) | Traefik + `/etc/hosts` explained |
| [docs/configuration.md](docs/configuration.md) | `config.json` & `frameworks.json` schemas |
| [docs/extending.md](docs/extending.md) | Add engines, frameworks, generators |
| [docs/troubleshooting.md](docs/troubleshooting.md) | Common issues & fixes |
| [docs/faq.md](docs/faq.md) | Frequently asked questions |
| [docs/contributing.md](docs/contributing.md) | Coding conventions, PR process |
| [docs/security.md](docs/security.md) | Security model & threat boundaries |
| [CHANGELOG.md](CHANGELOG.md) | Release notes & breaking changes |

## 🖼 Logo & Brand Assets

All brand assets live in [`assets/`](assets/):

- `logo.png` — 512×512 PNG, used in this README and the TUI header.
- `logo.txt` — ANSI/Sixel-friendly terminal art.
- `logo.ansi` — full color ANSI variant.
- `css/style.scss` — source for any web/TUI styling.

If you fork Kreabox, please keep the original `logo.png` attribution to Kreabox Lab.

## 🤝 Contributing

We welcome issues, feature requests, and pull requests. Please read [docs/contributing.md](docs/contributing.md) for:

- Code style & bash best practices
- How to add a new engine / framework
- How to run the included sanity checks
- PR template and review process

## 🔒 Security

Kreabox is a **local development tool**. It is **not** intended for production use.

- See [docs/security.md](docs/security.md) for the full threat model.
- Report vulnerabilities privately (see `SECURITY.md`).

## 🗺 Roadmap

- Built-in HTTPS mode (self-signed wildcard for `*.local`).
- Database sidecars (MySQL / Postgres / Redis) per project.
- A web UI that mirrors the TUI.
- Plugin system for third-party engines (Rust, Ruby, Elixir, .NET).

Vote on features by opening an issue with the `enhancement` label.

## 🐛 Troubleshooting

Most issues are answered by the [Troubleshooting Guide](docs/troubleshooting.md) and [FAQ](docs/faq.md). If you hit a wall:

```bash
./kserver list              # check active state
docker compose ps           # check container state
./kserver logs blog.local   # tail project logs
docker logs dev-proxy -f    # tail Traefik logs
```

## 📄 License

[MIT](LICENSE) © 2026 Kreabox Lab
