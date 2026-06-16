# Routing & DNS

This document explains how a request to `http://blog.local` reaches the right project container.

## The path, end to end

```
1. Browser: GET http://blog.local/

2. Operating system:
   /etc/hosts lookup → 127.0.0.1

3. Local TCP connection to 127.0.0.1:80

4. Traefik container (reverse-proxy) bound to host :80
   - Reads Host header: blog.local
   - Looks up routers for Host(`blog.local`)

5. Docker label on the app-blog_local container:
   traefik.http.routers.blog_local.rule=Host(`blog.local`)
   traefik.http.services.blog_local.loadbalancer.server.port=80

6. Traefik forwards the request to app-blog_local:80
   (the internal container port, NOT the host port — there is none
    for project containers; only Traefik publishes host ports)

7. App server (Apache / nodemon / air / uvicorn / mvn) returns a response
```

The same Traefik container handles every project. Project containers are isolated on a private bridge network and are not directly reachable from the host.

## Traefik configuration in the generated compose

The `reverse-proxy` service is defined in `kserver` (see `generate_compose`):

```yaml
services:
  reverse-proxy:
    image: traefik:v2.11
    container_name: dev-proxy
    command:
      - "--api.insecure=true"
      - "--providers.docker=true"
      - "--providers.docker.exposedbydefault=false"
      - "--entrypoints.web.address=:80"
    ports:
      - "80:80"
      - "8080:8080"
    volumes:
      - "/var/run/docker.sock:/var/run/docker.sock:ro"
    networks:
      - dev_network
```

Key points:

- `--api.insecure=true` exposes the dashboard on port 8080.
- `--providers.docker=true` makes Traefik read labels from running containers.
- `--providers.docker.exposedbydefault=false` requires each project to **opt in** with `traefik.enable=true`.
- Docker socket is mounted read-only so Traefik can list containers.

## Labels on each project container

```yaml
labels:
  - "traefik.enable=true"
  - "traefik.http.routers.<safe_domain>.rule=Host(`<domain>`)"
  - "traefik.http.services.<safe_domain>.loadbalancer.server.port=<target_port>"
```

Where:

- `<safe_domain>` = `<domain>` with `.` replaced by `_` (Traefik router IDs cannot contain dots).
- `<target_port>` = the port the app listens on inside the container. For PHP this is always `80`; for Node/Python/Spring/Golang it's the project's `local_port`.

## The `dev_network` bridge

All project containers join the same bridge network as Traefik:

```yaml
networks:
  dev_network:
    driver: bridge
```

This is how Traefik resolves `app-blog_local` to the container's IP via Docker's embedded DNS.

## Traefik dashboard

Open <http://localhost:8080> to see all routers, services, and health. Useful for debugging "why isn't my route working" — look at the Routers tab to confirm the Host rule and target port are correct.

## /etc/hosts sync

`kserver sync` rewrites `/etc/hosts`. The file is structured with a managed block:

```text
# ... user-managed entries above ...
# --- KREABOX DYNAMIC HOSTS START ---
127.0.0.1 blog.local
127.0.0.1 api.local
127.0.0.1 nest.local
# --- KREABOX DYNAMIC HOSTS END ---
# ... user-managed entries below ...
```

- The block is identified by start/end markers.
- `awk` strips it on every sync; the new block is then appended.
- Idempotent — running `sync` twice produces the same file.
- `sudo` is required to write `/etc/hosts` on most systems.

### Sudo handling

The script uses `sudo tee` to write the file. To avoid the password prompt on every sync, add a NOPASSWD rule for `tee` (or use a one-time macOS `sudo` cache).

### Why `.local`?

Kreabox defaults to `.local` because:

- mDNS (`.local`) is widely used but not universally resolvable; explicit `/etc/hosts` is more reliable.
- `.local` doesn't collide with any real TLD.
- It's memorable: `myapp.local` clearly signals "local development".

You can use any domain. Just be careful not to use a real domain (e.g. `google.com.local`) that could be intercepted by an upstream resolver.

## What if I want HTTPS?

The default setup is HTTP only. For HTTPS, you can:

1. Use a self-signed wildcard cert: mount it into the Traefik container and add `--entrypoints.websecure.address=:443` + a TLS section to the labels.
2. Use Traefik's `certresolver` with Let's Encrypt (only works with public DNS, so not applicable to `.local`).

A future Kreabox release may add a built-in `--tls` mode. Until then, edit the generated `docker-compose.yml` (and remember to run `kserver reload` after any regenerate).

## Why Traefik and not Nginx / Caddy?

- **Traefik** is Docker-native: it reads labels directly from the Docker socket, which means the entire routing table is encoded in `docker-compose.yml`. No separate config file, no reloads.
- The dynamic discovery aligns perfectly with Kreabox's "edit JSON → regenerate compose → reapply" model.
- Traefik's API/dashboard (`localhost:8080`) is a great debugging tool for free.

## Next

- [Configuration](configuration.md) — JSON schemas and field meanings.
- [Architecture](architecture.md) — bigger picture, including the engine state machine.
