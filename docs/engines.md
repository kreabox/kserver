# Engines

An **engine** is a base Docker image for a programming language. Each engine is a thin layer of OS + runtime + dev tooling, and every project is built on top of one engine.

## Supported engines

| ID | Language | Base image | Extras | Default port |
| :--- | :--- | :--- | :--- | :--- |
| `node` | JavaScript / TypeScript | `node:20-alpine` | `git`, `bash`, `curl`, `tzdata`, `nodemon` (global) | `3000` |
| `php` | PHP | `php:8.2-apache` | Composer, `pdo_mysql`, `mysqli`, `zip`, `gd`, `mbstring`, `a2enmod rewrite headers` | `80` |
| `golang` | Go | `golang:1.22-alpine` | `git`, `bash`, `curl`, `build-base`, `air` (live reload) | `8080` |
| `spring` | Java | `eclipse-temurin:21-jdk-alpine` | `bash`, `curl`, `git`, `maven`, `gradle` | `8080` |
| `python` | Python | `python:3.11-alpine` | `bash`, `curl`, `git`, `gcc`, `musl-dev` (for cgo wheels) | `8000` |

> All engine images are pulled/built on demand the first time you add a project for that engine. Subsequent runs reuse the cached image.

## Engine state

Each engine has an on/off flag in `services/config.json`:

```json
{
  "engines": {
    "node": true,
    "php": true,
    "golang": false,
    "spring": false,
    "python": true
  }
}
```

- `true` (default) — engine is active; its projects are emitted into `docker-compose.yml` and routed.
- `false` — engine is disabled; existing projects are kept in `config.json` but stopped, and the generated compose omits them.

You can toggle engines from:

- TUI → key **e** → **Manajemen Engine** → press the engine number.
- CLI → `./kserver engine toggle <engine>`.

## Engine-specific behaviour

### Node

- Container port is forwarded to the host only via Traefik (no host port mapping).
- `node_modules` is mounted as a named volume to survive rebuilds.
- Start commands come from `engines/frameworks.json`. Most use `npm run dev`.

### PHP

- **The container is the web server** — Apache listens on port 80 inside the container. Traefik's `loadbalancer.server.port` is forced to `80` regardless of the project's `local_port`.
- The `local_port` field is preserved in config for compatibility, but the generated compose ignores it for PHP.
- `vendor` (Composer) and `/tmp/composer-cache` are mounted as named volumes for non-native PHP frameworks.

### Golang

- `air` is installed for live-reload when used.
- Module cache (`/go/pkg/mod`) and build cache (`/root/.cache/go-build`) are mounted as named volumes.

### Spring

- Maven (`/root/.m2`) and Gradle (`/root/.gradle`) caches are mounted as named volumes.
- Frameworks: `springboot` (via `mvn spring-boot:run`) and `jakartaee` (via Jetty EE10 Maven plugin).

### Python

- `/root/.cache/pip` is mounted as a named volume.
- Frameworks run via `python -m`, `flask`, `uvicorn`, or `manage.py`. The start command uses `__PORT__` which is substituted at compose-generation time.

## Adding a new engine

See [Extending Kreabox](extending.md#adding-a-new-engine). At a glance:

1. Create `engines/<id>/Dockerfile` with the base image and dev tools.
2. Add the engine ID to `SUPPORTED_ENGINES` in `kserver` (line ~210) and to the engine map in `engine_language` / `engine_name`.
3. Add a default port in `default_port_for_framework` and a case branch in `compose_environment_lines`, `compose_dependency_mounts`, `compose_dependency_volume_names`.
4. Add a framework entry in `engines/frameworks.json` and (optionally) a generator script.
