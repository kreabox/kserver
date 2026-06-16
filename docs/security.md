# Security

> **TL;DR**: Kreabox is a **local development tool**. It is not designed to be exposed to a network or the public internet. Do not run real workloads or real secrets through it.

## 🎯 Intended use

Kreabox Server is designed to:

- Run on a **single developer machine** (macOS, Linux, or WSL 2).
- Bind services to `127.0.0.1` (or the loopback bridge).
- Operate on local source code in `www_workdir/`.
- Use a Traefik reverse proxy with **plain HTTP** and **no authentication**.

It is **not** designed for, and has not been audited for:

- Multi-user / multi-tenant environments.
- Exposing services on `0.0.0.0` or a public network.
- Production-grade isolation, sandboxing, or secret management.
- HIPAA, PCI-DSS, SOC 2, or similar compliance regimes.

If you need any of the above, run the generated `docker-compose.yml` behind a hardened reverse proxy (Caddy with `on_demand_tls`, Traefik + `certresolver`, or a service mesh) and remove the `dev-proxy` from the generated file.

## 🛡 Threat model

| Asset | Exposure | Notes |
| :--- | :--- | :--- |
| `/etc/hosts` | Modified by `kserver sync` using `sudo` | The Kreabox-managed block is bracketed by `KREABOX DYNAMIC HOSTS START/END` markers and is safe to remove manually. |
| Host ports `80`, `8080` | Bound by the Traefik container | `80` serves project traffic; `8080` serves the Traefik dashboard with `--api.insecure=true`. |
| `/var/run/docker.sock` | Mounted **read-only** into the Traefik container | Traefik needs it to read container labels. Mounting it read-only limits blast radius if Traefik were compromised. |
| Source code | Bind-mounted into project containers at `/var/www/html` | Edits on the host are visible inside the container, and vice versa. |
| Dependency caches | Stored as **named Docker volumes** | Survive `docker compose down` (use `down -v` to wipe). |
| Project environment variables | Visible via `docker inspect` and in the generated `docker-compose.yml` | Do **not** put real secrets in there. |

### What Kreabox does **not** do

- No TLS, no HTTPS by default.
- No authentication on the Traefik dashboard.
- No secrets management (no Vault, no `.env` injection of credentials into project containers, no KMS).
- No network policies between project containers (they share the `dev_network` bridge).
- No resource limits (CPU, memory) on project containers.
- No automatic security updates for engine images.

## 🚨 Reporting a vulnerability

Please **do not** open a public issue for security problems.

1. Email `security@kreabox.dev` (placeholder — replace with the real address).
2. Include:
   - A short description of the issue and its impact.
   - Steps to reproduce.
   - The Kreabox version (`./kserver help` shows it).
3. Allow up to **72 hours** for an initial response.
4. We follow **coordinated disclosure**: we will work with you on a fix and a release timeline before any public write-up.

If the issue is acknowledged, you will be credited in the release notes (unless you prefer to stay anonymous).

## 🧹 Hardening checklist (if you really must expose Kreabox)

If you understand the risks and still want to expose Kreabox on a LAN, at minimum:

- [ ] Change the Traefik entrypoint to bind on a non-default port (e.g. `8880:80`).
- [ ] Disable the Traefik dashboard: remove `--api.insecure=true` and instead use a TCP-forwarded SSH tunnel.
- [ ] Enable a TLS entrypoint with a real certificate (Let's Encrypt via `certresolver`).
- [ ] Add an authentication middleware in front of every Traefik router.
- [ ] Pin engine image digests (not tags) in your custom Dockerfiles.
- [ ] Run `docker compose` as a non-root user where possible.
- [ ] Set `read_only: true` and `cap_drop: [ALL]` on every project container.
- [ ] Set `mem_limit`, `cpus`, and `pids_limit` per project.
- [ ] Audit the `Dockerfile` for every engine you use; remove packages you don't need.
- [ ] Do not mount the Docker socket into Traefik. Instead, use a network-level proxy (HAProxy, Caddy) outside Docker.

None of these are supported by the `kserver` script out of the box. You will be forking the project.

## 🔐 Secrets & credentials

- The generated `docker-compose.yml` is in the working tree. **Do not commit secrets to it.**
- Kreabox does not read any `.env` file by default. If you need env vars in a project, add them to the project's source code (e.g. a `phpunit.xml`, `.env.local`) — they will be bind-mounted in.
- For the `kserver` script itself, no credentials are needed. It uses `sudo` only to write `/etc/hosts`.

## 📦 Supply chain

- Engine images are pulled from Docker Hub (and `eclipse-temurin` for the Spring engine). Pin your digests if you care about reproducibility.
- Traefik is pulled from Docker Hub (`traefik:v2.11`).
- `kserver` depends on:
  - `bash` ≥ 4
  - `jq` ≥ 1.6
  - `docker compose` v2
  - `sudo`
- All four are first-party or widely-audited packages. No `npm install` for the manager itself.

## 🆘 If something goes wrong

- **Suspect a compromise of a project container**: `./kserver stop && docker compose down -v && ./kserver start`.
- **Suspect a bad `docker-compose.yml`**: `./kserver generate` to regenerate from JSON; `git checkout docker-compose.yml` if needed.
- **Suspect `/etc/hosts` corruption**: remove the `KREABOX DYNAMIC HOSTS` block manually, then `./kserver sync`.
- **Need to wipe everything**: see [FAQ → How do I uninstall Kreabox?](faq.md#how-do-i-uninstall-kreabox).

## Next

- [Architecture](architecture.md) — how the moving parts are wired.
- [Contributing](contributing.md) — PR process.
- [Troubleshooting](troubleshooting.md) — common non-security issues.
