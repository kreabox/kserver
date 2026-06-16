# CLI Reference

`kserver` is both an **Interactive TUI** (run with no arguments) and a **headless CLI**. This page is the headless reference. For the TUI, see the [TUI Guide](tui-guide.md).

## Synopsis

```bash
./kserver [command] [args...]
```

Without arguments, `kserver` enters interactive mode.

## Global behaviour

- All commands read state from `services/config.json` (the source of truth).
- State-mutating commands atomically rewrite that file using `jq`, then mirror it to `engines/config.json`, regenerate `docker-compose.yml`, and apply with `docker compose up -d --remove-orphans`.
- Output uses ANSI colour codes; piped output strips them naturally.
- Exit codes: `0` on success, non-zero on user error / Docker failure.

## Environment & stack commands

### `start`

Start the Traefik reverse proxy and all active project containers.

```bash
./kserver start
```

Equivalent to: regenerate compose → `docker compose up -d --remove-orphans`.

### `stop`

Stop and remove all containers (but **not** the project source code or named volumes).

```bash
./kserver stop
```

### `reload`

Regenerate `docker-compose.yml` from current state and reapply.

```bash
./kserver reload
```

Use this after manually editing `services/config.json` or `engines/frameworks.json`.

### `generate`

Regenerate `docker-compose.yml` without invoking Docker. Useful for diffing or committing.

```bash
./kserver generate
# alias: compose
```

### `sync`

Rewrite `/etc/hosts` with all active domains pointing at `127.0.0.1`.

```bash
./kserver sync
```

Prompts for `sudo` if required. Idempotent: the previous Kreabox block is replaced cleanly.

## Project commands

### `list`

Print a tree of all projects, grouped by engine, with active state and ports.

```bash
./kserver list
```

### `detail <domain>`

Print full info for one project: engine, framework, port, container state, start command, workdir, IDE hints, and a CLI hint string.

```bash
./kserver detail blog.local
```

### `add <domain> <engine> <folder> <port> [framework]`

Scaffold a new project.

```bash
./kserver add blog.local php blog 80 laravel
./kserver add api.local python api 8000 fastapi
./kserver add goapi.local golang goapi 8080     # uses default framework
```

| Positional | Description |
| :--- | :--- |
| `domain` | e.g. `blog.local` |
| `engine` | `node`, `php`, `golang`, `spring`, `python` |
| `folder` | Project folder name (created under `www_workdir/<engine>/`) |
| `port` | Internal container port |
| `framework` | Optional. Defaults to `engines/frameworks.json` default for the engine. |

The framework-specific generator script (`engines/generators/<engine>/<framework>.sh`) is invoked with `PROJECT_ENGINE`, `PROJECT_FRAMEWORK`, `PROJECT_DIR`, `PROJECT_PORT`, `PROJECT_DOMAIN`, `PROJECT_APP_NAME`. Then the entry is added to `services/config.json`, the compose file is regenerated, and the new container is started.

### `toggle <domain>`

Flip the `active` flag for a project.

```bash
./kserver toggle blog.local
```

Inactive projects are kept on disk but excluded from the generated compose.

### `delete <domain> [--rm-folder]`

Remove a project from `config.json` and the compose.

```bash
./kserver delete blog.local
./kserver delete blog.local --rm-folder   # also removes www_workdir/.../blog
```

## Project actions

### `cli <domain> [command...]`

Open an interactive bash shell inside the project's container (workdir `/var/www/html`), or run a one-off command:

```bash
./kserver cli blog.local                              # shell
./kserver cli blog.local composer require pestphp/pest
./kserver cli nest.local npm install axios
./kserver cli goapi.local go mod tidy
```

Aliases: `shell`.

### `ide [domain] [ide]`

Open the project in a detected IDE. With no domain, the TUI prompts. With a domain and no IDE, the TUI prompts for the IDE.

```bash
./kserver ide blog.local          # pick IDE interactively
./kserver ide blog.local code     # open in VS Code
./kserver ide blog.local cursor   # open in Cursor
```

Aliases: `open`. Use `./kserver ide list` to see which IDEs were detected.

### `browse <domain>`

Open `http://<domain>` in the default browser.

```bash
./kserver browse blog.local
```

Aliases: `browser`, `web`.

### `logs <domain>`

Tail live logs (`--tail=100 -f`) for the project's container.

```bash
./kserver logs blog.local
```

Aliases: `log`.

## Engine management

Engines are language-level on/off switches. Disabling an engine stops all of its projects without deleting them.

```bash
./kserver engine list                       # show all engines + state
./kserver engine start golang               # enable golang + start its projects
./kserver engine stop golang                # disable golang + stop its projects
./kserver engine toggle golang              # flip state
```

## Help & misc

```bash
./kserver help       # built-in usage
./kserver ide list   # list detected IDEs
```

## Exit codes

| Code | Meaning |
| :--- | :--- |
| `0` | Success |
| `1` | User error (missing args, unsupported engine/framework, port not numeric) |
| `2` | Docker / compose failure |

## Shell completions

A small bash completion sketch (drop into `~/.bashrc` or `~/.zshrc`):

```bash
_kserver_complete() {
  local cmds="start stop reload generate sync list detail add toggle delete cli ide browse logs engine help"
  COMPREPLY=( $(compgen -W "${cmds}" -- "${COMP_WORDS[1]}") )
}
complete -F _kserver_complete ./kserver
```

## Next

- [TUI Guide](tui-guide.md) — when you want to drive the same actions interactively.
- [Configuration](configuration.md) — when you'd rather edit the JSON directly.
