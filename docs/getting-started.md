# Getting Started

This guide walks you from a clean machine to a running project in about five minutes.

## 1. Prerequisites

| Tool | Version | Check |
| :--- | :--- | :--- |
| Docker | 20.10+ with Compose v2 | `docker compose version` |
| `jq` | 1.6+ | `jq --version` |
| `bash` | 4+ | `bash --version` |
| `sudo` | any | `sudo -nv` |

### Install `jq`

```bash
# macOS
brew install jq

# Ubuntu / Debian
sudo apt install jq

# Fedora
sudo dnf install jq
```

> The `kserver` script aborts immediately with a clear error if `jq` is missing.

## 2. Clone & boot

```bash
git clone <your-fork-url> kreabox-server
cd kreabox-server
chmod +x kserver          # one-time
./kserver
```

You'll be greeted by the **Interactive TUI**. The status panel shows:

- Traefik reverse-proxy state (`RUNNING` / `STOPPED`).
- Counts: active / runnable / total projects.
- Installed IDEs and browser launchers.
- Per-engine distribution (`node:1 | php:2 | …`).
- Active engines list.

## 3. Add your first project (TUI)

1. Press **6** → **Tambah Project**.
2. Enter a domain (e.g. `blog.local`).
3. Pick an engine, e.g. `php`.
4. Pick a framework, e.g. `Laravel`.
5. Enter a folder name (e.g. `blog`).
6. Accept the default port (`80` for Laravel).
7. Wait for the generator to scaffold the project under `www_workdir/php/blog/`.
8. When prompted, allow the `/etc/hosts` sync (it needs `sudo`).

## 4. Start the environment

Press **1** → **Jalankan Environment**. You should see:

- Traefik reverse proxy container starting.
- Your project's container being built and started.
- Traefik dashboard at <http://localhost:8080>.

## 5. Visit your project

Open <http://blog.local> in your browser. The Laravel skeleton responds with a JSON payload containing `app`, `framework`, and `domain`.

## 6. Iterate on the code

Edit any file under `www_workdir/php/blog/`. The changes are live-mounted into the container, so:

- PHP / Apache re-reads files on the next request.
- For framework hot-reload (e.g. `nodemon`, `air`), the engine image already includes the watcher — just leave the container running.

To open the project in an editor from the TUI, press **o** → **Buka Project di IDE**.

## 7. Add a second project (different engine)

Repeat the wizard, but pick `python` → `Flask` with domain `api.local` and folder `api`. The TUI now lists both projects grouped by engine. Traefik routes each domain automatically — no extra config required.

## 8. Tear down

```bash
./kserver stop          # stops all containers, preserves config
# or
./kserver toggle api.local   # disable a single project
```

To remove a project entirely, use the TUI **8** → **Hapus Project** menu, or via CLI:

```bash
./kserver delete blog.local --rm-folder
```

## 9. Same flow, fully headless

The TUI is a thin wrapper around the CLI. The same workflow as a single shell pipeline:

```bash
./kserver add blog.local php blog 80 laravel
echo "127.0.0.1 blog.local" | sudo tee -a /etc/hosts   # or use ./kserver sync
./kserver start
```

## Next steps

- [Architecture](architecture.md) — understand what's happening under the hood.
- [CLI Reference](cli-reference.md) — learn every command.
- [TUI Guide](tui-guide.md) — master the interactive menus.
