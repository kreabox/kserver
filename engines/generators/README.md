# Project Generator Plugins

KServer loads framework metadata from `engines/frameworks.json`.

To add a framework:

1. Add a framework entry under the matching engine in `engines/frameworks.json`.
2. Optionally add a generator script at:

   `engines/generators/<engine>/<framework>.sh`

If a matching script exists, KServer runs it instead of the built-in fallback generator.

Generator scripts receive these environment variables:

- `PROJECT_ENGINE`
- `PROJECT_FRAMEWORK`
- `PROJECT_DIR`
- `PROJECT_PORT`
- `PROJECT_DOMAIN`
- `PROJECT_APP_NAME`

The script should write project files into `PROJECT_DIR` and exit non-zero if generation fails.
