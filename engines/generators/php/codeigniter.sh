#!/usr/bin/env bash
set -euo pipefail

app_name="${PROJECT_APP_NAME:-app}"
project_dir="${PROJECT_DIR:?PROJECT_DIR is required}"
project_domain="${PROJECT_DOMAIN:-localhost}"

mkdir -p \
  "${project_dir}/app/Config" \
  "${project_dir}/app/Controllers" \
  "${project_dir}/public" \
  "${project_dir}/writable/cache" \
  "${project_dir}/writable/logs" \
  "${project_dir}/writable/session" \
  "${project_dir}/writable/uploads"

cat > "${project_dir}/composer.json" <<EOF
{
  "name": "kreabox/${app_name}",
  "type": "project",
  "require": {
    "php": "^8.2",
    "codeigniter4/framework": "^4.5"
  },
  "autoload": {
    "psr-4": {
      "App\\\\": "app/",
      "Config\\\\": "app/Config/"
    }
  }
}
EOF

cat > "${project_dir}/spark" <<'EOF'
#!/usr/bin/env php
<?php

require 'vendor/autoload.php';

use CodeIgniter\CLI\Console;
use Config\Paths;

$console = new Console(new CodeIgniter\CodeIgniter(new Paths()));
$console->run();
EOF
chmod +x "${project_dir}/spark"

cat > "${project_dir}/app/Config/Paths.php" <<'EOF'
<?php

namespace Config;

use CodeIgniter\Config\Paths as BasePaths;

class Paths extends BasePaths
{
    public string $systemDirectory = __DIR__ . '/../../vendor/codeigniter4/framework/system';
    public string $appDirectory = __DIR__ . '/..';
    public string $writableDirectory = __DIR__ . '/../../writable';
    public string $testsDirectory = __DIR__ . '/../../tests';
    public string $viewDirectory = __DIR__ . '/../Views';
}
EOF

cat > "${project_dir}/app/Config/Routes.php" <<'EOF'
<?php

use CodeIgniter\Router\RouteCollection;

/**
 * @var RouteCollection $routes
 */
$routes->get('/', 'Home::index');
EOF

cat > "${project_dir}/app/Config/App.php" <<EOF
<?php

namespace Config;

use CodeIgniter\Config\BaseConfig;

class App extends BaseConfig
{
    public string \$baseURL = 'http://${project_domain}/';
    public array \$allowedHostnames = [];
    public string \$indexPage = '';
    public string \$uriProtocol = 'REQUEST_URI';
    public string \$defaultLocale = 'en';
    public bool \$negotiateLocale = false;
    public array \$supportedLocales = ['en'];
    public string \$appTimezone = 'UTC';
    public string \$charset = 'UTF-8';
    public bool \$forceGlobalSecureRequests = false;
    public array \$proxyIPs = [];
    public bool \$CSPEnabled = false;
}
EOF

cat > "${project_dir}/app/Controllers/Home.php" <<EOF
<?php

namespace App\Controllers;

use CodeIgniter\Controller;

class Home extends Controller
{
    public function index()
    {
        return \$this->response->setJSON([
            'app' => '${app_name}',
            'framework' => 'CodeIgniter',
            'domain' => '${project_domain}',
        ]);
    }
}
EOF

cat > "${project_dir}/public/index.php" <<'EOF'
<?php

use CodeIgniter\Boot;
use Config\Paths;

define('FCPATH', __DIR__ . DIRECTORY_SEPARATOR);

require FCPATH . '../vendor/autoload.php';
require FCPATH . '../app/Config/Paths.php';

$paths = new Paths();
require $paths->systemDirectory . '/Boot.php';

Boot::bootWeb($paths);
EOF

cat > "${project_dir}/.env" <<EOF
CI_ENVIRONMENT = development
app.baseURL = 'http://${project_domain}/'
EOF
