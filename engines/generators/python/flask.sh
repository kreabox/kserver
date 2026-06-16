#!/usr/bin/env bash
set -euo pipefail

app_name="${PROJECT_APP_NAME:-app}"
project_dir="${PROJECT_DIR:?PROJECT_DIR is required}"
project_domain="${PROJECT_DOMAIN:-localhost}"

mkdir -p "$project_dir"

cat > "${project_dir}/requirements.txt" <<EOF
flask==3.0.2
EOF

cat > "${project_dir}/app.py" <<EOF
from flask import Flask, jsonify

app = Flask(__name__)

@app.get("/")
def index():
    return jsonify(app="${app_name}", framework="Flask", domain="${project_domain}")
EOF
