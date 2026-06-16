# Kreabox Server

Kreabox Server is a highly dynamic, containerized local development environment powered by Docker and Traefik. It allows you to run multiple projects across different programming languages (Node.js, PHP, Golang, Spring, Python) concurrently, with automatic local domain routing (e.g., `myapp.local`).

## ✨ Features

- **Multi-Language Support**: Pre-configured development engines for Node.js, PHP, Golang, Python, and Java (Spring).
- **Auto-Routing**: Uses Traefik to automatically route `*.local` domains to their specific containers.
- **Project Isolation**: Automatically generates a dedicated Docker container for each active project.
- **Local DNS Sync**: Built-in tool to automatically synchronize your `/etc/hosts` file.
- **Dual Interface**: Manage everything via an elegant **Interactive TUI** (Text User Interface) or a fast **CLI mode**.
- **Dev-Ready Containers**: Engines come packed with hot-reloading tools like `nodemon` (Node), `air` (Golang), and package managers like `composer` (PHP).

## 📦 Prerequisites

Before using Kreabox Server, ensure you have the following installed on your machine:
- **Docker** & **Docker Compose**
- **jq** (Command-line JSON processor)
  - Ubuntu/Debian: `sudo apt install jq`
  - macOS: `brew install jq`

## 🚀 Getting Started

1. **Make the manager script executable** (if it isn't already):
   ```bash
   chmod +x kserver
   ```
2. **Launch the Interactive TUI**:
   ```bash
   ./kserver
   ```
3. Add a new project from the menu, and then select **Start Environment**.

## 💻 CLI Usage

If you prefer avoiding the interactive menu, you can use `kserver` directly as a CLI tool:

| Command | Description | Example |
| :--- | :--- | :--- |
| `start` | Start the Docker environment | `./kserver start` |
| `stop` | Stop the Docker environment | `./kserver stop` |
| `list` | List all active and inactive projects | `./kserver list` |
| `add` | Add a new project to the environment | `./kserver add blog.local php blog 80` |
| `toggle` | Toggle a project's active/inactive status | `./kserver toggle blog.local` |
| `delete` | Delete a project | `./kserver delete blog.local --rm-folder` |
| `reload` | Regenerate config and apply to Docker | `./kserver reload` |
| `sync` | Sync active domains to `/etc/hosts` | `./kserver sync` |
| `help` | Show the help manual | `./kserver help` |

## 📂 Directory Structure

```text
.
├── engines/                 # Base Dockerfiles for each language
│   ├── golang/              # Golang 1.22 + Air
│   ├── node/                # Node 20 + Nodemon
│   ├── php/                 # PHP 8.2 Apache + Composer + PDO/GD
│   ├── python/              # Python 3.11
│   ├── spring/              # Java 21 JDK + Maven + Gradle
│   └── config.json          # Persistent backup of project configurations
├── services/
│   └── config.json          # Main Database for active routing maps
├── www_workdir/             # Your workspace (Source codes go here)
│   ├── php/blog/...
│   └── node/api/...
├── docker-compose.yml       # (Auto-generated) Main orchestrator
├── kserver                  # The CLI/TUI Management Tool
└── SPEC.md                  # System Specifications
```

## 🛠 How It Works Under The Hood

1. **State Management**: Every time you add or modify a project, `kserver` updates the `services/config.json` database.
2. **Composition**: `kserver` parses the JSON database and dynamically generates a `docker-compose.yml` file.
3. **Routing**: Traefik acts as a Reverse Proxy container reading Docker labels generated in the `docker-compose.yml`. When you access `http://myapp.local`, Traefik seamlessly forwards the traffic to the corresponding container's internal port.
