# FAQ

### Is Kreabox a production-grade tool?

No. It's a **local development environment orchestrator** designed to run on a single developer machine. It assumes Docker, `sudo`, and `127.0.0.1`-only traffic. Do not point real domains at it.

### Can I run Kreabox on Windows?

The `kserver` script is bash, and the Docker setup assumes Linux-style networking. Kreabox works on **WSL 2** (Windows Subsystem for Linux). Run it from inside the WSL distribution. For full GUI integration (open IDE/browser from inside `kserver`), WSL's `interop` is enough on Windows 11.

### Why not Docker Compose profiles or labels from the start?

Kreabox **is** a thin generator for `docker-compose.yml` + Traefik labels. We chose to keep a high-level JSON manifest (`services/config.json`) because:

- It maps 1:1 to the TUI/CLI command set.
- It is human-editable without knowing Docker Compose syntax.
- It separates "what projects exist" from "how Docker is configured".

### Why bash and not Go / Node / Python?

Bash is the only runtime that is essentially guaranteed on every developer machine, with zero install step. `kserver` is intentionally a single self-contained file. The trade-off is the script is long (~2400 LOC), but it is well-commented and easy to hack on.

### Can I run multiple Traefik instances?

The generated `docker-compose.yml` includes a single `reverse-proxy` service. To run multiple (e.g. for a multi-host swarm), fork the `generate_compose` function and split it across files. We do not test that path.

### How are `node_modules` and other caches persisted?

Each project gets named volumes for its dependency cache (e.g. `kserver_<safe_domain>_node_modules`). The volumes survive `docker compose down` but are removed by `docker compose down -v`.

### Can I add a database container per project?

Yes — extend `generate_compose` to emit a `db-<safe_domain>` service next to `app-<safe_domain>`. Add connection-string env vars via `compose_environment_lines`. To keep the change survive regenerates, edit `kserver` and commit it.

### Where is the `SPEC.md` referenced in older README copies?

The current README links to `docs/` for the full specification. The older single-file `SPEC.md` has been split into the per-topic files in this folder.

### How do I migrate a project from Kreabox to a non-Kreabox setup?

The project folder (`www_workdir/<engine>/<project>`) is self-contained. The only Kreabox-specific bits are:

- The `KREABOX_*` env vars (ignore).
- The container start command (port `0.0.0.0` is intentional; switch back to `127.0.0.1` for non-container use).
- The `/var/www/html` working directory (rename if you want).

Everything else (composer.json, package.json, pom.xml, requirements.txt, go.mod) is standard.

### Does Kreabox support HTTPS for `.local` domains?

Not out of the box. The reverse proxy listens on plain HTTP. You can add a self-signed cert by mounting it into the Traefik container and adding TLS args to the `reverse-proxy` service. See [Routing & DNS](routing-dns.md#what-if-i-want-https).

### Can I disable specific engines while keeping their projects?

Yes. `./kserver engine stop golang` sets `engines.golang = false` in `config.json`. The Golang projects remain in `nginx.host[]` with `active: true`, but the generated compose omits them. Run `./kserver engine start golang` to bring them back.

### Does Kreabox support Docker Compose v1?

No. The script uses `docker compose` (with a space), which is the v2 plugin syntax. If you only have Compose v1 (`docker-compose` with a hyphen), install the v2 plugin.

### Will my projects work after I delete `docker-compose.yml` and re-run `kserver`?

Yes. `docker-compose.yml` is generated from `services/config.json`. As long as your `www_workdir/<engine>/<project>` source code is intact, `kserver generate && docker compose up -d` will bring everything back.

### How do I uninstall Kreabox?

```bash
./kserver stop                      # stop containers
docker compose down -v              # remove containers and volumes
# Then delete the kreabox-server directory.
```

Your source code in `www_workdir/` will be deleted too (it's just a directory). The Kreabox block in `/etc/hosts` remains until you manually remove the `# --- KREABOX DYNAMIC HOSTS … ---` block or run `sudo` cleanup.
