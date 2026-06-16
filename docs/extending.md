# Extending Kreabox

Kreabox is intentionally data-driven. Most customisations do not require touching `kserver` at all — you only edit JSON and (optionally) drop in generator scripts.

## Adding a new framework

This is the most common extension. It works for any combination of engine + framework.

### 1. Register the framework in `engines/frameworks.json`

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

> The `start_command` should be a single line. Use `sh -c '…'` to chain multiple commands. `__PORT__` is substituted with the project's `local_port` at compose-generation time.

That's the minimum. The framework is now selectable from the TUI (`Pilih framework`) and the CLI:

```bash
./kserver add api.local node api 3000 fastify
```

Without a generator, `kserver` will still scaffold a minimal project by falling back to a generic HTML stub. To get a real starter, add a generator.

### 2. (Optional) Add a generator script

Create `engines/generators/node/fastify.sh`:

```bash
#!/usr/bin/env bash
set -euo pipefail

app_name="${PROJECT_APP_NAME:-app}"
project_dir="${PROJECT_DIR:?PROJECT_DIR is required}"
project_port="${PROJECT_PORT:-3000}"
project_domain="${PROJECT_DOMAIN:-localhost}"

mkdir -p "${project_dir}/src"

cat > "${project_dir}/package.json" <<EOF
{
  "name": "${app_name}",
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev":   "node --watch src/server.js",
    "start": "node src/server.js"
  },
  "dependencies": {
    "fastify": "^4.27.0"
  }
}
EOF

cat > "${project_dir}/src/server.js" <<EOF
import Fastify from "fastify";

const app = Fastify({ logger: true });

app.get("/", async () => ({
  app: "${app_name}",
  framework: "Fastify",
  domain: "${project_domain}"
}));

app.listen({ host: "0.0.0.0", port: ${project_port} });
EOF
```

`chmod +x` it. From now on, every `kserver add ... fastify` will run this script with the standard env vars:

- `PROJECT_ENGINE`
- `PROJECT_FRAMEWORK`
- `PROJECT_DIR` — absolute path of the project folder
- `PROJECT_PORT`
- `PROJECT_DOMAIN`
- `PROJECT_APP_NAME`

The script must `exit 0` on success. If it returns non-zero, `kserver` aborts the add and prints an error.

### 3. Test

```bash
./kserver add myapi.local node myapi 3000 fastify
./kserver reload
open http://myapi.local    # macOS, or visit manually
```

## Adding a new engine

More invasive. You need to:

1. Create `engines/<id>/Dockerfile`.
2. Register the engine ID in `kserver` (in `SUPPORTED_ENGINES` around line 210, and in the `engine_language` / `engine_name` case statements).
3. Add the engine to the `engines` map in `services/config.json` (and the default `engines` block in `ensure_engines_config`).
4. Add a case branch in:
   - `compose_environment_lines` (env vars)
   - `compose_dependency_mounts` (named cache volumes)
   - `compose_dependency_volume_names` (volume name registration)
5. Add at least one framework in `engines/frameworks.json`.
6. Optionally add generator scripts under `engines/generators/<id>/`.

### `compose_environment_lines`

```bash
compose_environment_lines() {
  local engine="$1"
  case "$engine" in
    myengine)
      echo "      MYENGINE_ENV: \"dev\""
      ;;
    # … existing cases …
  esac
}
```

### `compose_dependency_mounts` & `compose_dependency_volume_names`

These two functions are usually kept in sync. Example for a Ruby engine:

```bash
compose_dependency_mounts() {
  # …
  myengine)
    echo "      - ${volume_prefix}_bundle:/app/vendor/bundle"
    ;;
  # …
}

compose_dependency_volume_names() {
  # …
  myengine)
    echo "${volume_prefix}_bundle"
    ;;
  # …
}
```

The first declares the bind mount, the second registers the volume in the bottom-level `volumes:` block of the generated compose.

## Customising project behaviour without a new framework

You can override the start command of any project by editing its `start_command` field in `services/config.json`:

```jsonc
{
  "domain": "blog.local",
  "workdir": "www_workdir/php/blog",
  "engine": "php",
  "framework": "laravel",
  "start_command": "sh -c 'composer install --no-dev && php artisan octane:start --server=swoole --host=0.0.0.0 --port=80'",
  "local_port": 80,
  "active": true
}
```

After saving, run `./kserver reload`. The container will use the new start command.

## Customising the Traefik reverse proxy

The simplest way is to extend `kserver`'s `generate_compose` to add extra `command:` arguments or extra volumes to the `reverse-proxy` service. For a one-off change you can also edit the generated `docker-compose.yml` directly — but it will be lost on the next regenerate. Persist the change in `kserver`.

## Adding a new IDE

`ide_catalog` in `kserver` is a heredoc listing every supported IDE in `id|label|kind|detect|launcher` form. Append a new line:

```text
fleet|JetBrains Fleet|cli|fleet|fleet
```

- `kind` is either `cli` (use `command -v <detect>`) or `app` (use `open -Ra <detect>`).
- For `kind=cli`, `detect` is the binary name on `PATH` and `launcher` is the command to invoke with the project path.
- For `kind=app`, both `detect` and `launcher` are the macOS app name (used with `open -a`).

## Versioning your extensions

If you maintain private engines/frameworks, keep them in a fork of Kreabox and version the JSON files. When upgrading, reconcile changes from upstream before re-applying your customisations.

## Next

- [Configuration](configuration.md) — schemas reference.
- [Architecture](architecture.md) — system overview.
