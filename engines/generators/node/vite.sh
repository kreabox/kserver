#!/usr/bin/env bash
set -euo pipefail

app_name="${PROJECT_APP_NAME:-app}"
project_dir="${PROJECT_DIR:?PROJECT_DIR is required}"
project_port="${PROJECT_PORT:-5173}"
project_domain="${PROJECT_DOMAIN:-localhost}"

mkdir -p "${project_dir}/src"

cat > "${project_dir}/package.json" <<EOF
{
  "name": "${app_name}",
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite --host 0.0.0.0 --port ${project_port}",
    "build": "vite build",
    "preview": "vite preview --host 0.0.0.0 --port ${project_port}"
  },
  "dependencies": {
    "@vitejs/plugin-react": "^4.2.1",
    "vite": "^5.2.0",
    "react": "^18.2.0",
    "react-dom": "^18.2.0"
  },
  "devDependencies": {}
}
EOF

cat > "${project_dir}/index.html" <<EOF
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>${app_name}</title>
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.jsx"></script>
  </body>
</html>
EOF

cat > "${project_dir}/src/main.jsx" <<EOF
import React from "react";
import { createRoot } from "react-dom/client";
import "./style.css";

function App() {
  return (
    <main>
      <h1>${app_name}</h1>
      <p>Vite app for ${project_domain}</p>
    </main>
  );
}

createRoot(document.getElementById("root")).render(<App />);
EOF

cat > "${project_dir}/src/style.css" <<EOF
body {
  margin: 0;
  font-family: system-ui, sans-serif;
  background: #f6f8fb;
  color: #111827;
}

main {
  min-height: 100vh;
  display: grid;
  place-content: center;
  text-align: center;
}
EOF
