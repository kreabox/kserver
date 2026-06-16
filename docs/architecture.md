# Architecture

This document explains how Kreabox Server fits together — the moving parts, the data flow, and the lifecycle of a project.

## 1. Bird's-eye view

```
                    ┌─────────────────────────────┐
   host browser ──▶│  /etc/hosts (127.0.0.1 *.local) │
                    └──────────────┬───────────────┘
                                   │ http://blog.local:80
                                   ▼
                    ┌─────────────────────────────┐
                    │  Traefik reverse-proxy      │
                    │  (container: dev-proxy)     │
                    └──────────────┬───────────────┘
                                   │ Host(`blog.local`)
                                   ▼
                    ┌─────────────────────────────┐
                    │  app-blog_local container   │
                    │  (PHP 8.2 Apache + Laravel) │
                    └──────────────┬───────────────┘
                                   │ bind mount
                                   ▼
                    ┌─────────────────────────────┐
                    │  www_workdir/php/blog/      │  ← your code
                    └─────────────────────────────┘
```

The `kserver` script is the brain that wires these pieces together.

## 2. Components

### 2.1 `kserver` (bash)

A single, self-contained bash script (~2400 LOC) that implements both the CLI and the TUI. It depends only on `jq`, `docker compose`, and `bash` ≥ 4.

Internally it is organised into five sections:

| Section | Purpose |
| :--- | :--- |
| **1. UI helpers** | `draw_main_header`, `draw_header`, `draw_row`, `draw_sep`, `msg_success`, `msg_error`, `menu_three_cols`, etc. |
| **2. Core actions** | `generate_compose`, `sync_hosts`, `sync_config_file`, `project_add/toggle/delete/list`. |
| **2.5 Engine mgmt** | `engine_state`, `set_engine_state`, `apply_engine_state`, `engine_list`. |
| **3. TUI** | `interactive_mode` — the main loop of the interactive menu. |
| **4. Standard CLI** | `usage` + the `case "$ACTION"` router at the bottom of the file. |

### 2.2 `services/config.json`

The **source of truth**. It has two top-level keys:

```jsonc
{
  "engines": {
    "node": true,
    "php":  true,
    "golang": false,
    "spring": false,
    "python": true
  },
  "nginx": {
    "host": [
      {
        "domain": "blog.local",
        "workdir": "www_workdir/php/blog",
        "engine": "php",
        "framework": "laravel",
        "start_command": "sh -c 'composer install && …'",
        "local_port": 80,
        "active": true
      }
    ]
  }
}
```

- `engines` — global on/off switch per language. Only projects whose engine is `true` are emitted into `docker-compose.yml`.
- `nginx.host[]` — every project. `active: false` means the project exists in config but is not routed/started.

### 2.3 `engines/frameworks.json`

The **framework catalog**. Lists every framework the TUI/CLI can pick, the default port, and the start command template (with a `__PORT__` placeholder).

### 2.4 `engines/<language>/Dockerfile`

A minimal base image per language. For example, `engines/node/Dockerfile` is:

```dockerfile
FROM node:20-alpine
RUN apk add --no-cache git bash curl tzdata
WORKDIR /var/www/html
RUN npm install -g nodemon
```

All project containers are built from the matching engine's Dockerfile at first use.

### 2.5 `engines/generators/<engine>/<framework>.sh`

Per-framework scaffolding scripts. They run with these env vars:

- `PROJECT_ENGINE`
- `PROJECT_FRAMEWORK`
- `PROJECT_DIR` — absolute path
- `PROJECT_PORT`
- `PROJECT_DOMAIN`
- `PROJECT_APP_NAME`

The script must write project files into `$PROJECT_DIR` and exit `0` on success.

### 2.6 `engines/config.json`

A **mirror** of `services/config.json` updated via `sync_config_file` on every change. Treat it as a read-only backup; the manager always reads from `services/config.json`.

### 2.7 `services/traefix/dynamic.yml`

An optional dynamic Traefik file provider. The main routing path uses Docker labels (auto-discovered), so this file is a legacy/alternative path that can be enabled in advanced setups.

### 2.8 `docker-compose.yml`

**Auto-generated** by `kserver generate` (or any command that mutates state). It is regenerated on every `add` / `toggle` / `delete` / `engine` / `reload`. Don't hand-edit it — your changes will be lost.

It contains:

- `reverse-proxy` — Traefik v2.11 with the Docker provider, exposing host ports `80` and `8080`.
- `app-<domain>` — one per active project. Each has:
  - `build: ./engines/<engine>` — first build pulls/builds the base image.
  - `working_dir: /var/www/html` — bind-mounted to your `www_workdir/<engine>/<folder>`.
  - Traefik labels: `traefik.http.routers.<name>.rule=Host(\`<domain>\`)` and the matching `loadbalancer.server.port`.
  - Named volumes for dependency caches (`node_modules`, `vendor`, `pip`, `m2`, `gradle`, `go/pkg/mod`, etc.) so rebuilds don't redownload.

## 3. Lifecycle of a project

```
           ┌────────────────────────────────────────────┐
           │                                            │
           ▼                                            │
   ┌───────────────┐   add    ┌──────────────────┐      │
   │  (no config)  │─────────▶│  config.json     │      │
   └───────────────┘          │  project: added  │      │
                              └────────┬─────────┘      │
                                       │                │
                                       ▼                │
                              ┌──────────────────┐      │
                              │  generate_compose│      │
                              └────────┬─────────┘      │
                                       │                │
                                       ▼                │
                              ┌──────────────────┐      │
                              │  docker compose  │      │
                              │  up -d           │      │
                              └────────┬─────────┘      │
                                       │                │
                                       ▼                │
                              ┌──────────────────┐      │
                              │  app-...running  │      │
                              └────────┬─────────┘      │
                                       │                │
                          toggle/delete│                │
                                       ▼                │
                              ┌──────────────────┐      │
                              │  config.json     │──────┘
                              │  project: hidden │
                              └──────────────────┘
```

## 4. State writes

Every state-changing command follows the same pattern:

1. Edit `services/config.json` with `jq` to a temp file, then `mv` atomically.
2. Call `sync_config_file` to mirror it to `engines/config.json`.
3. Call `generate_compose` to regenerate `docker-compose.yml`.
4. Run `docker compose up -d --remove-orphans` to apply.

This is what makes the system crash-safe: at every step, the JSON is the source of truth, and Docker state is reconciled from it.

## 5. Engine toggling

Toggling an engine (e.g. `golang` off) does the following in `apply_engine_state`:

1. `set_engine_state` writes `engines.golang = false` to `config.json`.
2. Lists the active project services for that engine (e.g. `app-goapi_local`).
3. `docker compose stop` and `rm -f` for those services.
4. Regenerate `docker-compose.yml` (which now omits those services).
5. `docker compose up -d --remove-orphans` to apply.

Re-enabling is symmetric: it just regenerates and starts.

## 6. DNS

Kreabox does not run a DNS server. Instead, `sync_hosts`:

1. Reads every active project's `domain` from `config.json`.
2. Uses `awk` to strip the existing `# --- KREABOX DYNAMIC HOSTS START/END ---` block from `/etc/hosts`.
3. Re-appends the block with `127.0.0.1 <domain>` lines.
4. Writes the new file back via `sudo tee /etc/hosts`.

This means deletion of the block is automatic and the file is idempotent — you can run `sync` as many times as you like.

## 7. Dependency caching

`compose_dependency_mounts` and `compose_dependency_volume_names` map engines to the paths that hold heavy artifacts:

| Engine | Mounted paths |
| :--- | :--- |
| `node` | `/var/www/html/node_modules` |
| `php` (non-native) | `/var/www/html/vendor`, `/tmp/composer-cache` |
| `golang` | `/go/pkg/mod`, `/root/.cache/go-build` |
| `python` | `/root/.cache/pip` |
| `spring` | `/root/.m2`, `/root/.gradle` |

Each one becomes a named volume in `docker-compose.yml` so it survives `docker compose down` (but not `docker compose down -v`).

## 8. Reverse proxy

The `reverse-proxy` service is the only container that publishes host ports:

```yaml
ports:
  - "80:80"
  - "8080:8080"   # Traefik dashboard
```

All project containers stay on the private `dev_network` bridge. They are reachable from Traefik via container name (DNS resolution) and exposed to Traefik only through the `Host(...)` label rule.

## 9. CLI in-project

`./kserver cli <domain> [cmd...]` runs `docker compose exec --workdir /var/www/html [-it] <service> bash`. This is the gateway to:

- Running package installers (e.g. `composer require`, `npm install <pkg>`).
- Running migrations (`php artisan migrate`, `python manage.py migrate`).
- Opening an interactive shell for ad-hoc debugging.

Because the working directory is always `/var/www/html` (the bind mount), commands operate on the same files you edit in your IDE.

## 10. Failure modes

| Failure | Recovery |
| :--- | :--- |
| `config.json` becomes invalid JSON | `jq` will error — restore from `engines/config.json` mirror or a git checkout. |
| Stale `docker-compose.yml` after manual edit | Run `./kserver reload` to regenerate. |
| `/etc/hosts` drift | Run `./kserver sync`. |
| Container fails to build | Inspect `docker compose logs -f <service>`. The engine `Dockerfile` is the suspect. |
| Port collision on host | Traefik only binds `80` / `8080`. Inner project ports are isolated on the bridge network. |

## Next

- [Configuration](configuration.md) — field-level reference for both JSON files.
- [Routing & DNS](routing-dns.md) — host-to-container path in detail.
