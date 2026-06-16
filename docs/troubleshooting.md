# Troubleshooting

Common problems and how to fix them.

## `jq: command not found`

`kserver` requires `jq` ≥ 1.6. Install it:

```bash
brew install jq          # macOS
sudo apt install jq      # Debian/Ubuntu
sudo dnf install jq      # Fedora
```

## `/etc/hosts` is not being updated

`./kserver sync` requires `sudo`. If your password is not cached, you'll see the prompt. To avoid the prompt, configure `sudo` NOPASSWD for `tee` (or use a system that has `sudo` already cached).

Verify the file manually after syncing:

```bash
grep KREABOX /etc/hosts
# --- KREABOX DYNAMIC HOSTS START ---
# 127.0.0.1 blog.local
# --- KREABOX DYNAMIC HOSTS END ---
```

If the block is missing or empty, the projects in `services/config.json` are all `active: false`. Run `./kserver list` to confirm.

## `http://blog.local` does not resolve

1. **DNS check**: `ping blog.local` (or `nslookup blog.local`). It should return `127.0.0.1`. If not, run `./kserver sync`.
2. **Container check**: `docker compose ps`. Traefik (`dev-proxy`) and your `app-blog_local` should both be `Up`.
3. **Traefik route check**: open <http://localhost:8080>. Find the router `blog_local`. The rule should be `Host(\`blog.local\`)` and the service should point at port `80` (or the framework's port).
4. **Project logs**: `./kserver logs blog.local` to see if the app is binding correctly. PHP's Apache is on `80`; Node is on the project's `local_port` (default `3000`).
5. **Host port collision**: only Traefik publishes host ports (`80`, `8080`). Project ports are internal. If a project's port clashes with another container's, Traefik's Docker DNS will still resolve it by container name.

## `docker compose` complains about a stale service

After toggling a project or engine, the previously running container may be orphaned. `kserver` uses `up -d --remove-orphans` precisely to handle this. If you see warnings about resources in use:

```bash
docker compose down --remove-orphans
./kserver start
```

## `port is already allocated`

This happens when host port `80` is already used by another service (Apache, Nginx, another Docker stack). Either:

- Stop the conflicting service, or
- Edit the `reverse-proxy` service in `kserver`'s `generate_compose` to use a different port (e.g. `8081:80`).

Note: changing the host port requires you to add the port to every URL: `http://blog.local:8081`.

## Project fails to build

The most common cause is the engine's `Dockerfile` failing. To debug:

```bash
docker compose build app-blog_local --no-cache
```

Or directly:

```bash
docker build -f engines/php .
```

## `node_modules` keeps disappearing

Kreabox mounts `node_modules` as a named volume. If you delete the volume (`docker compose down -v`) or change the volume name in the generated compose, you'll lose it. If you want a clean install:

```bash
docker compose down
docker volume rm kserver_<safe_domain>_node_modules
./kserver start
```

## A project's port changed but the container still uses the old one

`kserver` always re-generates the compose on state changes, so this should not happen. If it does:

```bash
./kserver reload       # regenerate
docker compose up -d --force-recreate   # force a fresh container
```

## `services/config.json` is invalid JSON

`jq` will fail and `kserver` will abort. Restore from the mirror:

```bash
cp engines/config.json services/config.json
```

If the mirror is also broken, restore from git:

```bash
git checkout services/config.json
```

## Traefik dashboard is empty / no routers

- Confirm the project container has `traefik.enable=true` in its labels: `docker inspect app-blog_local | grep traefik`.
- Confirm Traefik is reading the Docker socket: `docker exec dev-proxy wget -qO- http://localhost:8080/api/overview`.
- Restart Traefik: `docker compose restart reverse-proxy`.

## Slow first build

Engine images are large (Alpine Node, PHP with extensions, JDK 21). Subsequent projects for the same engine reuse the image. To pre-pull all engines:

```bash
docker pull node:20-alpine
docker pull php:8.2-apache
docker pull golang:1.22-alpine
docker pull python:3.11-alpine
docker pull eclipse-temurin:21-jdk-alpine
```

## macOS: `open` does not work inside a container

That's expected — `open` is a host command. `kserver` calls `open` on the host when you run `./kserver browse <domain>`. Inside a container (e.g. via `kserver cli`), `open` is unavailable. Use a manual URL or `curl`.

## Logs grow unbounded

Named volumes survive `docker compose down`. If your Spring/Maven cache volume is huge:

```bash
docker volume ls | grep kserver
docker volume rm kserver_<safe_domain>_m2
```

## Getting more help

- Inspect the generated compose: `cat docker-compose.yml`.
- View a project's container logs: `./kserver logs blog.local`.
- View Traefik's logs: `docker logs dev-proxy -f`.
- Re-run the TUI for a clean state view: `./kserver`.

If you found a real bug, open an issue with the output of `./kserver list` and `docker compose ps`.
