#!/usr/bin/env bash
set -euo pipefail

app_name="${PROJECT_APP_NAME:-app}"
project_dir="${PROJECT_DIR:?PROJECT_DIR is required}"
project_domain="${PROJECT_DOMAIN:-localhost}"

mkdir -p "$project_dir"

cat > "${project_dir}/index.php" <<EOF
<?php
header('Content-Type: application/json');
echo json_encode([
    'app' => '${app_name}',
    'engine' => 'php',
    'framework' => 'Native',
    'domain' => '${project_domain}',
], JSON_PRETTY_PRINT);
EOF
