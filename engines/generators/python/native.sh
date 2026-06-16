#!/usr/bin/env bash
set -euo pipefail

app_name="${PROJECT_APP_NAME:-app}"
project_dir="${PROJECT_DIR:?PROJECT_DIR is required}"
project_port="${PROJECT_PORT:-8000}"
project_domain="${PROJECT_DOMAIN:-localhost}"

mkdir -p "$project_dir"

cat > "${project_dir}/app.py" <<EOF
from http.server import BaseHTTPRequestHandler, HTTPServer
import json

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        payload = {"app": "${app_name}", "engine": "python", "framework": "Native", "domain": "${project_domain}"}
        body = json.dumps(payload).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

HTTPServer(("0.0.0.0", ${project_port}), Handler).serve_forever()
EOF
