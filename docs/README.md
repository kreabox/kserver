<p align="center">
  <img src="../assets/logo.png" alt="Kreabox Server" width="160" />
</p>

# Kreabox Server Documentation

> The complete, structured reference for the **Kreabox Server** project — a Docker + Traefik powered local development orchestrator.

This folder mirrors the project's source of truth. If something in the README disagrees with the docs, **the docs win**. If something in the docs disagrees with the code, **the code wins** — please open an issue.

---

## 🗂 Table of Contents

### 1. Getting Started

| Document | What's inside |
| :--- | :--- |
| [Getting Started](getting-started.md) | Install prerequisites, scaffold your first project, and visit it in the browser. |
| [Quick Reference (README)](../README.md) | Top-level overview & feature list. |

### 2. Core Concepts

| Document | What's inside |
| :--- | :--- |
| [Architecture](architecture.md) | How the manager script, JSON state, Docker Compose, and Traefik fit together. |
| [Configuration](configuration.md) | `services/config.json` & `engines/frameworks.json` schemas and field reference. |
| [Routing & DNS](routing-dns.md) | How `*.local` hostnames reach the right container, plus the `/etc/hosts` block. |

### 3. Reference

| Document | What's inside |
| :--- | :--- |
| [CLI Reference](cli-reference.md) | Every `kserver` subcommand, flag, and example. |
| [TUI Guide](tui-guide.md) | Interactive menu map, key bindings, status panels. |
| [Engines](engines.md) | Catalog of supported engines (Node, PHP, Golang, Spring, Python). |
| [Frameworks](frameworks.md) | Catalog of supported frameworks per engine. |

### 4. Operations

| Document | What's inside |
| :--- | :--- |
| [Extending Kreabox](extending.md) | Add new engines, frameworks, and custom generator scripts. |
| [Troubleshooting](troubleshooting.md) | Diagnose & fix common issues. |
| [FAQ](faq.md) | Quick answers to frequent questions. |

### 5. Project Meta

| Document | What's inside |
| :--- | :--- |
| [Contributing](contributing.md) | Coding conventions, PR process, release workflow. |
| [Security](security.md) | Threat model, boundaries, responsible disclosure. |
| [Changelog](../CHANGELOG.md) | Release notes & breaking changes. |

---

## 🏛 Project Layout (high level)

```
kreabox-server/
├── kserver               # Bash CLI/TUI manager (the "brain")
├── docker-compose.yml    # Auto-generated; do not hand-edit
├── engines/              # Dockerfiles + framework generators
│   ├── <engine>/         # Base Dockerfile per language
│   ├── generators/       # Per-framework scaffolding scripts
│   ├── config.json       # Mirror of services/config.json
│   └── frameworks.json   # Framework catalog
├── services/             # State (config.json) + Traefik dyn config
├── www_workdir/          # Your source code (gitignored)
├── assets/               # Logo, TUI styles, brand assets
└── docs/                 # ← you are here
```

---

## 🚦 Reading Order

| If you are… | Start with… |
| :--- | :--- |
| 🆕 New to Kreabox | [Getting Started](getting-started.md) → [TUI Guide](tui-guide.md) |
| 🛠 Scripting the CLI | [CLI Reference](cli-reference.md) |
| 🧠 Hacking on internals | [Architecture](architecture.md) → [Configuration](configuration.md) |
| ➕ Adding a framework / engine | [Extending Kreabox](extending.md) |
| 🆘 Stuck on an error | [Troubleshooting](troubleshooting.md) → [FAQ](faq.md) |
| 🤝 Contributing code | [Contributing](contributing.md) |
| 🔒 Reporting a security issue | [Security](security.md) |

---

## 📐 Conventions used in this documentation

- Code blocks use the language tag (`bash`, `yaml`, `jsonc`, `dockerfile`).
- File paths are relative to the project root unless they start with `/`.
- `*.local` denotes the dynamic hostname convention.
- Traefik router IDs use the **safe domain** form (`.` → `_`), e.g. `blog.local` → `blog_local`.
- `<placeholder>` denotes a value you must replace.

## ✏️ Editing the docs

Docs are plain Markdown. To add a new page:

1. Create a `.md` file in this folder.
2. Add a row to the table above.
3. Link to it from related pages (each page has a "Next" section at the bottom).

Keep code samples runnable. If you reference a CLI command, verify it works against the current `kserver` before merging.

---

<p align="center">
  <sub>Logo: <a href="../assets/">assets/</a> · License: <a href="../LICENSE">MIT</a></sub>
</p>
