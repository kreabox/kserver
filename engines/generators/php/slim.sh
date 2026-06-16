#!/usr/bin/env bash
set -euo pipefail

app_name="${PROJECT_APP_NAME:-app}"
project_dir="${PROJECT_DIR:?PROJECT_DIR is required}"
project_domain="${PROJECT_DOMAIN:-localhost}"

mkdir -p "${project_dir}/public"

cat > "${project_dir}/composer.json" <<EOF
{
  "require": {
    "slim/slim": "^4.13",
    "slim/psr7": "^1.6"
  }
}
EOF

cat > "${project_dir}/public/index.php" <<EOF
<?php
require __DIR__ . '/../vendor/autoload.php';

\$app = Slim\Factory\AppFactory::create();

\$app->get('/', function (\$request, \$response) {
    \$response->getBody()->write(json_encode([
        'app' => '${app_name}',
        'framework' => 'Slim',
        'domain' => '${project_domain}',
    ], JSON_PRETTY_PRINT));
    return \$response->withHeader('Content-Type', 'application/json');
});

\$app->run();
EOF

cat > "${project_dir}/index.php" <<EOF
<?php
require __DIR__ . '/public/index.php';
EOF
