#!/usr/bin/env bash
set -euo pipefail

app_name="${PROJECT_APP_NAME:-app}"
project_dir="${PROJECT_DIR:?PROJECT_DIR is required}"
project_domain="${PROJECT_DOMAIN:-localhost}"

mkdir -p \
  "${project_dir}/app/Http/Controllers" \
  "${project_dir}/bootstrap/cache" \
  "${project_dir}/config" \
  "${project_dir}/public" \
  "${project_dir}/routes" \
  "${project_dir}/storage/app" \
  "${project_dir}/storage/framework/cache" \
  "${project_dir}/storage/framework/sessions" \
  "${project_dir}/storage/framework/views" \
  "${project_dir}/storage/logs"

cat > "${project_dir}/composer.json" <<EOF
{
  "name": "kreabox/${app_name}",
  "type": "project",
  "require": {
    "php": "^8.2",
    "laravel/framework": "^11.0"
  },
  "autoload": {
    "psr-4": {
      "App\\\\": "app/"
    }
  },
  "scripts": {
    "post-autoload-dump": [
      "Illuminate\\\\Foundation\\\\ComposerScripts::postAutoloadDump"
    ]
  },
  "config": {
    "optimize-autoloader": true,
    "sort-packages": true
  }
}
EOF

cat > "${project_dir}/artisan" <<'EOF'
#!/usr/bin/env php
<?php

use Illuminate\Foundation\Application;
use Symfony\Component\Console\Input\ArgvInput;

define('LARAVEL_START', microtime(true));

require __DIR__.'/vendor/autoload.php';

$app = require_once __DIR__.'/bootstrap/app.php';

$status = $app->handleCommand(new ArgvInput);
exit($status);
EOF
chmod +x "${project_dir}/artisan"

cat > "${project_dir}/bootstrap/app.php" <<'EOF'
<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(web: __DIR__.'/../routes/web.php')
    ->withMiddleware(function (Middleware $middleware) {
    })
    ->withExceptions(function (Exceptions $exceptions) {
    })
    ->create();
EOF

cat > "${project_dir}/bootstrap/providers.php" <<'EOF'
<?php

return [
];
EOF

cat > "${project_dir}/routes/web.php" <<EOF
<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return response()->json([
        'app' => '${app_name}',
        'framework' => 'Laravel',
        'domain' => '${project_domain}',
    ]);
});
EOF

cat > "${project_dir}/public/index.php" <<'EOF'
<?php

use Illuminate\Foundation\Application;
use Illuminate\Http\Request;

define('LARAVEL_START', microtime(true));

require __DIR__.'/../vendor/autoload.php';

$app = require_once __DIR__.'/../bootstrap/app.php';

$app->handleRequest(Request::capture());
EOF

cat > "${project_dir}/.env" <<EOF
APP_NAME=${app_name}
APP_ENV=local
APP_KEY=
APP_DEBUG=true
APP_URL=http://${project_domain}
LOG_CHANNEL=stack
CACHE_STORE=file
SESSION_DRIVER=file
QUEUE_CONNECTION=sync
DB_CONNECTION=sqlite
EOF
