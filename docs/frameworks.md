# Frameworks

A **framework** is a project scaffolding template bound to an engine. Frameworks are registered in [`engines/frameworks.json`](../engines/frameworks.json) and (optionally) backed by a generator script in `engines/generators/<engine>/<framework>.sh`.

## Catalog

### Node (`node`)

| ID | Label | Default port | Start command |
| :--- | :--- | :--- | :--- |
| `nestjs` | NestJS | `3000` | `sh -c 'npm install && npm run dev'` |
| `nextjs` | Next.js | `3000` | `sh -c 'npm install && npm run dev'` |
| `vite` | Vite | `5173` | `sh -c 'npm install && npm run dev'` |
| `express` | Express | `3000` | `sh -c 'npm install && npm run dev'` |
| `native` | Native | `3000` | _(start command comes from generator)_ |

**Generators:** all four have explicit `engines/generators/node/<framework>.sh` scripts that scaffold:
- `package.json` with the right deps
- Entrypoint files (`src/main.ts` for NestJS, `index.html` + `src/main.jsx` for Vite, `server.js` for Express)
- Build configs (`tsconfig.json`, `nest-cli.json`, `vite.config.js` …) where applicable

### PHP (`php`)

| ID | Label | Default port | Start command |
| :--- | :--- | :--- | :--- |
| `laravel` | Laravel | `80` | `sh -c 'composer install && (php artisan key:generate --force --ansi || true) && php artisan serve --host=0.0.0.0 --port=80'` |
| `slim` | Slim | `80` | `sh -c 'composer install && apache2-foreground'` |
| `codeigniter` | CodeIgniter | `80` | `sh -c 'composer install && php spark serve --host 0.0.0.0 --port 80'` |
| `native` | Native | `80` | _(none; serve via Apache with `index.php`)_ |

**Generators:** Laravel & Slim have dedicated scripts. CodeIgniter and native fall back to the built-in `generate_project_template` paths in `kserver`.

### Golang (`golang`)

| ID | Label | Default port | Start command |
| :--- | :--- | :--- | :--- |
| `nethttp` | net/http | `8080` | `sh -c 'go mod download && go run .'` |
| `gin` | Gin | `8080` | `sh -c 'go mod download && go run .'` |

**Generators:** built-in paths in `kserver` write a `go.mod` and a minimal `main.go` for each.

### Python (`python`)

| ID | Label | Default port | Start command |
| :--- | :--- | :--- | :--- |
| `django` | Django | `8000` | `sh -c 'pip install -r requirements.txt && python manage.py migrate --noinput && python manage.py runserver 0.0.0.0:__PORT__'` |
| `flask` | Flask | `8000` | `sh -c 'pip install -r requirements.txt && flask --app app run --host 0.0.0.0 --port __PORT__'` |
| `fastapi` | FastAPI | `8000` | `sh -c 'pip install -r requirements.txt && uvicorn main:app --host 0.0.0.0 --port __PORT__'` |
| `native` | Native | `8000` | `python app.py` |

**Generators:** Flask has a dedicated script. The other three are built-in.

### Spring (`spring`)

| ID | Label | Default port | Start command |
| :--- | :--- | :--- | :--- |
| `springboot` | Spring Boot | `8080` | `mvn spring-boot:run` |
| `jakartaee` | Jakarta EE | `8080` | `mvn org.eclipse.jetty.ee10:jetty-ee10-maven-plugin:12.0.7:run -Djetty.http.host=0.0.0.0 -Djetty.http.port=__PORT__` |

**Generators:** built-in paths in `kserver` write a `pom.xml` and a minimal `Application.java` for Spring Boot.

## The `__PORT__` placeholder

The `start_command` field in `engines/frameworks.json` supports a `__PORT__` token. At compose-generation time, `kserver` substitutes it with the project's `local_port`. This is what lets Django/Flask/FastAPI start on a custom port.

## CLI hints

For each engine:framework combination, `project_cli_hint` provides framework-specific shell hints shown in the TUI **Detail Project** view and in `./kserver cli <domain>`:

```text
nestjs:   npm run dev | npm run build | nest generate module <name>
nextjs:   npm run dev | npm run build | npx next telemetry disable
vite:     npm run dev | npm run build | npm run preview
express:  npm run dev | node server.js | npm install <package>
laravel:  php artisan | php artisan route:list | composer require <package>
slim:     composer install | composer require <package>
django:   python manage.py runserver 0.0.0.0:8000 | python manage.py makemigrations
flask:    flask --app app run --host 0.0.0.0 --port 8000
fastapi:  uvicorn main:app --host 0.0.0.0 --port 8000
gin:      go run . | go test ./... | go mod tidy
springboot: mvn spring-boot:run | mvn test | mvn package
```

## Adding a new framework

See [Extending Kreabox](extending.md#adding-a-new-framework). At a glance:

1. Append a framework entry in `engines/frameworks.json` (id, label, port, start_command).
2. Optionally drop `engines/generators/<engine>/<id>.sh` to scaffold a starter project.

The framework becomes available in the TUI "Pilih framework" prompt and the `./kserver add ... <framework>` argument immediately on the next invocation.
