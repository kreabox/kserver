# Changelog

All notable changes to **Kreabox Server** are documented here. The format is based on [Keep a Changelog](https://keepachangelog.com/), and this project adheres to [Semantic Versioning](https://semver.org/).

> Versions are tagged in git as `vX.Y.Z`. Unreleased work lives on `main`.

## [Unreleased]

### Added
- Comprehensive documentation suite under `docs/`.
- `docs/contributing.md` — contributor workflow, style guide, test matrix.
- `docs/security.md` — threat model & responsible disclosure policy.
- `CHANGELOG.md` (this file) — release notes.

### Changed
- `README.md` — refreshed with badge row, brand-asset section, contributing & security pointers, and a roadmap preview.

### Fixed
- (none)

## [1.0.0] — 2026-XX-XX

### Added
- **Multi-engine orchestration** for Node.js 20, PHP 8.2 (Apache), Golang 1.22, Spring (Temurin 21), and Python 3.11.
- **Interactive TUI** with live status panel, engine distribution, IDE and browser counters.
- **Headless CLI** mirroring every TUI action.
- **Traefik v2.11** reverse proxy with Docker-provider-based routing for `*.local` domains.
- **Local DNS sync** via `kserver sync` (idempotent, marker-bracketed `/etc/hosts` block).
- **Framework catalog** with 14 default frameworks:
  - Node: NestJS, Next.js, Vite, Express
  - PHP: Laravel, Slim, CodeIgniter, Native
  - Golang: net/http, Gin
  - Python: Django, Flask, FastAPI, Native
  - Spring: Spring Boot, Jakarta EE
- **Engine toggles** — disable a language without deleting its projects.
- **Per-project IDE integration** — VS Code, Cursor, JetBrains family (PhpStorm, WebStorm, GoLand, PyCharm, IntelliJ), and any custom `open -a` or `command` target.
- **CLI in-container** — open a shell or run one-off commands inside any project's container.
- **Persistent dependency caches** — `node_modules`, `vendor`, `pip`, `m2`, `gradle`, `go/pkg/mod` survive `down` via named volumes.
- **Crash-safe state** — `services/config.json` is the source of truth; mirrors to `engines/config.json`; `docker-compose.yml` is regenerated on every state change.
- **Brand assets** — `assets/logo.png`, `logo.txt`, `logo.ansi`, `css/style.scss`.
- **Generators** — drop a `<engine>/<framework>.sh` script under `engines/generators/` to scaffold custom starter projects.

### Notes
- Initial public release of the bash-based orchestration tool.
- Built for macOS, Linux, and WSL 2. Windows native (PowerShell) is not supported.

---

## Versioning

- **MAJOR** — incompatible changes to `services/config.json` schema, breaking CLI behavior, or removal of an engine.
- **MINOR** — new engine, new framework, new CLI subcommand, or backward-compatible feature.
- **PATCH** — bug fix, doc update, internal refactor, or dependency bump that does not change user-facing behavior.

## Support matrix

| Engine | Tested versions | Notes |
| :--- | :--- | :--- |
| Node | 20.x (Alpine) | LTS line as of 2026 |
| PHP | 8.2 (Apache) | Composer 2.x |
| Golang | 1.22 (Alpine) | `air` for live reload |
| Spring | Temurin 21 JDK | Maven 3.9 + Gradle 8 |
| Python | 3.11 (Alpine) | `pip` 23+ |
| Traefik | 2.11 | Docker provider |
| Docker Compose | v2.20+ | `docker compose` (with space) |

## Deprecation policy

- We will mark features as **deprecated** for at least one minor release before removal.
- Engines and frameworks that prove unmaintained upstream will be moved to a community-maintained list before being removed from the default catalog.

## See also

- [docs/README.md](docs/README.md) — full documentation index.
- [docs/security.md](docs/security.md) — security policy.
- [docs/contributing.md](docs/contributing.md) — how to send a PR.
