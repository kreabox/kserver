#!/usr/bin/env bash
set -euo pipefail

app_name="${PROJECT_APP_NAME:-app}"
project_dir="${PROJECT_DIR:?PROJECT_DIR is required}"
project_domain="${PROJECT_DOMAIN:-localhost}"

mkdir -p "$project_dir"

cat > "${project_dir}/requirements.txt" <<EOF
fastapi==0.110.0
uvicorn[standard]==0.27.1
EOF

cat > "${project_dir}/main.py" <<EOF
from fastapi import FastAPI

app = FastAPI(title="${app_name}")

@app.get("/")
def index():
    return {"app": "${app_name}", "framework": "FastAPI", "domain": "${project_domain}"}
EOF
