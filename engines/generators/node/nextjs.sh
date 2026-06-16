#!/usr/bin/env bash
set -euo pipefail

app_name="${PROJECT_APP_NAME:-app}"
project_dir="${PROJECT_DIR:?PROJECT_DIR is required}"
project_port="${PROJECT_PORT:-3000}"
project_domain="${PROJECT_DOMAIN:-localhost}"

mkdir -p "${project_dir}/app"

cat > "${project_dir}/package.json" <<EOF
{
  "name": "${app_name}",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "dev": "next dev --hostname 0.0.0.0 --port ${project_port}",
    "build": "next build",
    "start": "next start --hostname 0.0.0.0 --port ${project_port}"
  },
  "dependencies": {
    "next": "^14.2.3",
    "react": "^18.2.0",
    "react-dom": "^18.2.0"
  }
}
EOF

cat > "${project_dir}/next.config.js" <<EOF
/** @type {import('next').NextConfig} */
const nextConfig = {};

module.exports = nextConfig;
EOF

cat > "${project_dir}/app/layout.jsx" <<EOF
import "./style.css";

export const metadata = {
  title: "${app_name}"
};

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
EOF

cat > "${project_dir}/app/page.jsx" <<EOF
export default function Page() {
  return (
    <main>
      <h1>${app_name}</h1>
      <p>Next.js app for ${project_domain}</p>
    </main>
  );
}
EOF

cat > "${project_dir}/app/style.css" <<EOF
body {
  margin: 0;
  font-family: system-ui, sans-serif;
  background: #f7fafc;
  color: #111827;
}

main {
  min-height: 100vh;
  display: grid;
  place-content: center;
  text-align: center;
}
EOF
