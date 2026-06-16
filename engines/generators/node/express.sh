#!/usr/bin/env bash
set -euo pipefail

app_name="${PROJECT_APP_NAME:-app}"
project_dir="${PROJECT_DIR:?PROJECT_DIR is required}"
project_port="${PROJECT_PORT:-3000}"
project_domain="${PROJECT_DOMAIN:-localhost}"

mkdir -p "$project_dir"

cat > "${project_dir}/package.json" <<EOF
{
  "name": "${app_name}",
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "node --watch server.js",
    "start": "node server.js"
  },
  "dependencies": {
    "express": "^4.18.3"
  }
}
EOF

cat > "${project_dir}/server.js" <<EOF
import express from "express";

const app = express();
const port = process.env.PORT || ${project_port};

app.get("/", (_req, res) => {
  res.json({
    app: "${app_name}",
    framework: "Express",
    domain: "${project_domain}"
  });
});

app.listen(port, "0.0.0.0", () => {
  console.log(\`${app_name} running on port \${port}\`);
});
EOF
