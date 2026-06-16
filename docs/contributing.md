# Contributing to Kreabox Server

Thank you for your interest in making Kreabox better! This guide covers the workflow, style, and review process.

## 📜 Code of Conduct

By participating, you agree to be respectful and constructive. We're a small project; assume good faith.

## 🧰 Repository layout

```
kreabox-server/
├── kserver              # The bash CLI/TUI (~2400 LOC)
├── engines/             # Base Dockerfiles + generators
├── services/            # JSON state + Traefik dynamic config
├── docs/                # Markdown documentation
├── assets/              # Logo, brand assets, TUI styles
└── www_workdir/         # (gitignored) user source code
```

The "source code" of Kreabox is the `kserver` script, the engine Dockerfiles, and the JSON catalogs. Everything else is generated or user data.

## ✅ Pre-flight checklist (before opening a PR)

1. `bash -n kserver` — bash syntax check passes.
2. `shellcheck kserver` (if installed) — no new warnings.
3. `./kserver generate` — succeeds against your modified config.
4. `./kserver list` / `./kserver detail <domain>` — behave as expected.
5. If you changed the README or `docs/`, run a Markdown linter (e.g. `markdownlint-cli2`).
6. If you added a new framework, **test the full lifecycle**:
   - add → start → browse → toggle off → toggle on → delete with `--rm-folder`.

## 🐛 Filing issues

- Use the **issue templates** (Bug report, Feature request, Question).
- Include the output of `./kserver list` and `docker compose ps`.
- For TUI bugs, attach a screenshot or screen recording.
- For build failures, include `docker compose build <service> --no-cache` output.

## 🌿 Branch & commit conventions

- Branch names: `feat/<short-slug>`, `fix/<short-slug>`, `docs/<short-slug>`, `chore/<short-slug>`.
- Commit messages: imperative mood, 50-char subject, optional body. Example:

  ```
  feat(node): add Fastify framework template
  
  Adds generators/node/fastify.sh and a framework entry in
  engines/frameworks.json so users can scaffold Fastify projects.
  ```

- One logical change per commit. Squash trivial WIP commits before review.

## 🎨 Style

### Bash (`kserver`)

- Shebang: `#!/usr/bin/env bash` and `set -euo pipefail` near the top of any sourced helper.
- Variables: `lower_snake_case` for locals, `UPPER_SNAKE_CASE` for module-level constants.
- Functions: `lower_snake_case`; long functions should be split into smaller helpers.
- Use `jq` for all JSON mutation. Never `sed` JSON.
- Quote your variables: `"${foo}"`.
- Prefer `[[ ... ]]` over `[ ... ]` for tests.
- When adding a new subcommand, register it in the bottom `case "$ACTION"` router and the `usage` function.

### JSON

- 2-space indentation.
- Keys ordered as: `engines` first, then `nginx.host[]` (each entry ordered as in [Configuration](configuration.md)).
- No trailing commas. Validate with `jq . services/config.json`.

### Dockerfiles

- Pin the base image to a specific minor version (e.g. `node:20-alpine`, not `node:latest`).
- Group `RUN` steps that install packages; clean the apk/apt cache in the same layer.
- Use `WORKDIR /var/www/html` to match the bind-mount path used by `kserver`.

### Markdown

- One H1 per file.
- Use sentence case for headings.
- Wrap code blocks with the correct language tag.

## 🧪 Manual test matrix

When you touch engine support, verify at least one project per affected engine:

| Engine | Smoke test |
| :--- | :--- |
| `node` | `./kserver add smoke.local node smoke 3000 nestjs` → start → `curl http://smoke.local` |
| `php` | `./kserver add smoke.local php smoke 80 laravel` → start → `curl http://smoke.local` |
| `python` | `./kserver add smoke.local python smoke 8000 flask` → start → `curl http://smoke.local` |
| `golang` | `./kserver add smoke.local golang smoke 8080 gin` → start → `curl http://smoke.local` |
| `spring` | `./kserver add smoke.local spring smoke 8080 springboot` → start → `curl http://smoke.local` |

Then `./kserver delete smoke.local --rm-folder` and confirm cleanup.

## 🔀 Pull request process

1. Open a **draft PR** early if you want feedback on the approach.
2. Keep the description focused on **why** (the code shows the **what**).
3. Reference the issue it closes: `Closes #123`.
4. CI must pass (Docker build smoke test, if configured).
5. A maintainer will review and may request changes. Please be patient — we test every change against all five engines before merging.
6. Squash-merge once approved.

## 🚀 Release process (maintainers only)

1. Bump the version in `kserver` (`KSERVER_VERSION` constant) and in `CHANGELOG.md`.
2. Open a PR titled `chore: release vX.Y.Z`.
3. After merge, tag `vX.Y.Z` and push:

   ```bash
   git tag -a vX.Y.Z -m "vX.Y.Z"
   git push origin vX.Y.Z
   ```

## 💡 Feature request etiquette

- Search existing issues first.
- Describe the **use case**, not just the solution.
- Be open to alternative implementations.

## 🙋 Questions?

Open a `question` issue or start a discussion. There's no Discord/Slack yet — the issue tracker is the source of truth.

## Next

- [Architecture](architecture.md) — system overview.
- [Extending Kreabox](extending.md) — practical recipes.
- [Security](security.md) — responsible disclosure.
