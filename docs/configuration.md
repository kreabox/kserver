# Configuration

Kreabox keeps its entire state in two JSON files plus the auto-generated `docker-compose.yml`. This page documents both schemas.

## `services/config.json` (source of truth)

Path: `services/config.json` (relative to the project root). The mirror at `engines/config.json` is auto-updated and is read-only from the user's perspective.

```jsonc
{
  "engines": {
    "node":   true,
    "php":    true,
    "golang": false,
    "spring": false,
    "python": true
  },
  "nginx": {
    "host": [
      // … array of project entries …
    ]
  }
}
```

### `engines` map

A boolean for each supported engine. When `false`, the engine is excluded from the generated compose and its projects are not started.

| Key | Type | Notes |
| :--- | :--- | :--- |
| `node` | bool | `true` enables Node.js engine |
| `php` | bool | `true` enables PHP engine |
| `golang` | bool | `true` enables Go engine |
| `spring` | bool | `true` enables Java/Spring engine |
| `python` | bool | `true` enables Python engine |

If the `engines` key is missing, `ensure_engines_config` backfills it with all engines set to `true`.

### `nginx.host[]` (projects)

Each project entry is a single object:

| Field | Type | Required | Description |
| :--- | :--- | :--- | :--- |
| `domain` | string | yes | Hostname (e.g. `blog.local`). Becomes the Traefik Host rule. |
| `workdir` | string | yes | Path under the project root (e.g. `www_workdir/php/blog`). Bind-mounted to `/var/www/html` in the container. |
| `engine` | string | recommended | One of `node`, `php`, `golang`, `spring`, `python`. If missing, inferred from the second segment of `workdir`. |
| `framework` | string | optional | Framework ID — must exist in `engines/frameworks.json`. Defaults to `native`. |
| `start_command` | string | optional | Override the framework's default start command. `__PORT__` is substituted with `local_port`. |
| `local_port` | number | yes | The port the app listens on inside the container (ignored for PHP, which is always 80). |
| `active` | bool | optional, default `true` | If `false`, the project exists in config but is excluded from the generated compose. |

### Example

```json
{
  "engines": { "node": true, "php": true, "golang": false, "spring": false, "python": true },
  "nginx": {
    "host": [
      {
        "domain": "test.local",
        "workdir": "www_workdir/python/test_app",
        "local_port": 8001,
        "active": true
      },
      {
        "domain": "nest.local",
        "workdir": "www_workdir/node/kreabox_nest",
        "engine": "node",
        "framework": "nestjs",
        "start_command": "sh -c 'npm install && npm run dev'",
        "local_port": 3000,
        "active": true
      }
    ]
  }
}
```

### Mutating `config.json` directly

You can. `kserver reload` will regenerate `docker-compose.yml` to match. Three things to watch:

1. Use `jq` to edit atomically: `jq '.nginx.host += [ … ]' services/config.json > tmp && mv tmp services/config.json`.
2. The `mirror` at `engines/config.json` is overwritten by `sync_config_file`; do not edit it.
3. The `active` field defaults to `true` when missing. If you want a project to exist but not run, set `active: false`.

## `engines/frameworks.json` (framework catalog)

Path: `engines/frameworks.json`. This is the catalog of frameworks the TUI/CLI can offer. Edit it to add or tweak frameworks.

```jsonc
{
  "engines": {
    "<engine>": {
      "default": "<framework_id>",
      "frameworks": [
        {
          "id":   "<framework_id>",
          "label": "<Human Label>",
          "port": <number>,
          "start_command": "sh -c '… __PORT__ …'"
        }
      ]
    }
  }
}
```

### Field reference

| Field | Type | Required | Description |
| :--- | :--- | :--- | :--- |
| `engines.<engine>` | object | yes | One entry per engine ID. |
| `engines.<engine>.default` | string | yes | The framework ID used when the user does not specify one. |
| `engines.<engine>.frameworks` | array | yes | Ordered list of supported frameworks. The first one is offered as default in the prompt. |
| `engines.<engine>.frameworks[].id` | string | yes | Unique framework ID. Used as the project `framework` field. |
| `engines.<engine>.frameworks[].label` | string | yes | Human-readable label shown in the TUI. |
| `engines.<engine>.frameworks[].port` | number | yes | Default `local_port` when adding a new project for this framework. |
| `engines.<engine>.frameworks[].start_command` | string | recommended | Container start command. The token `__PORT__` is replaced with the project's `local_port` at compose-generation time. Use an empty string to defer to the engine's default (PHP native). |

### Example: adding a framework

```diff
 {
   "engines": {
     "node": {
       "default": "nestjs",
       "frameworks": [
         { "id": "nestjs",  "label": "NestJS",  "port": 3000, "start_command": "sh -c 'npm install && npm run dev'" },
+        { "id": "fastify", "label": "Fastify", "port": 3000, "start_command": "sh -c 'npm install && npm run dev'" }
       ]
     }
   }
 }
```

After saving, run `./kserver reload` to make sure the TUI/CLI picks it up. Then `./kserver add api.local node api 3000 fastify` will use it.

## `engines/config.json` (mirror)

A bit-for-bit copy of `services/config.json`, updated by `sync_config_file` on every mutation. Treat it as a backup: the manager always reads from `services/config.json`.

If you manually edit `services/config.json` (e.g. to add a project via `jq`), copy it to the mirror:

```bash
cp services/config.json engines/config.json
```

## `docker-compose.yml` (auto-generated)

**Never hand-edit.** It is regenerated on every state change. To customise routing, do it through Traefik labels in the generator or via `engines/frameworks.json`.

The generated file contains:

- `reverse-proxy` — Traefik v2.11.
- `app-<safe_domain>` — one per active project. Each gets the engine's Dockerfile, bind-mounted source, env vars, named dependency-cache volumes, and Traefik labels.
- `dev_network` — the bridge network.
- `<safe_domain>_<cache>:` — one named volume per project, for `node_modules`, `vendor`, etc.

## Environment variables passed to project containers

Every project container receives a standard set of env vars (see `generate_compose`):

| Var | Value |
| :--- | :--- |
| `KREABOX_DOMAIN` | The project's `domain` |
| `KREABOX_ENGINE` | The engine ID |
| `KREABOX_FRAMEWORK` | The framework ID |
| `KREABOX_PORT` | The project's `local_port` |
| `PORT` | Same as `KREABOX_PORT` |
| `HOST` | `0.0.0.0` |

Engine-specific env vars (see `compose_environment_lines`):

| Engine | Extra env |
| :--- | :--- |
| `node` | `NODE_ENV=development` |
| `php` | `APP_ENV=local`, `CI_ENVIRONMENT=development`, `COMPOSER_CACHE_DIR=/tmp/composer-cache` |
| `python` | `PYTHONUNBUFFERED=1`, `PIP_CACHE_DIR=/root/.cache/pip` |
| `spring` | `SPRING_PROFILES_ACTIVE=local` |
| `golang` | _(none)_ |

## Next

- [Routing & DNS](routing-dns.md) — how the labels map to Traefik routes.
- [Extending Kreabox](extending.md) — practical recipes for adding engines/frameworks.
