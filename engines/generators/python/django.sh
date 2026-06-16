#!/usr/bin/env bash
set -euo pipefail

app_name="${PROJECT_APP_NAME:-app}"
project_dir="${PROJECT_DIR:?PROJECT_DIR is required}"
project_domain="${PROJECT_DOMAIN:-localhost}"

mkdir -p "${project_dir}/app"

cat > "${project_dir}/requirements.txt" <<EOF
django==5.0.3
EOF

cat > "${project_dir}/manage.py" <<EOF
#!/usr/bin/env python
import os
import sys

if __name__ == "__main__":
    os.environ.setdefault("DJANGO_SETTINGS_MODULE", "app.settings")
    from django.core.management import execute_from_command_line
    execute_from_command_line(sys.argv)
EOF
chmod +x "${project_dir}/manage.py"

cat > "${project_dir}/app/__init__.py" <<EOF
EOF

cat > "${project_dir}/app/settings.py" <<EOF
SECRET_KEY = "dev-secret-key"
DEBUG = True
ROOT_URLCONF = "app.urls"
ALLOWED_HOSTS = ["*"]
INSTALLED_APPS = ["django.contrib.contenttypes", "django.contrib.auth"]
DATABASES = {"default": {"ENGINE": "django.db.backends.sqlite3", "NAME": "db.sqlite3"}}
DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"
EOF

cat > "${project_dir}/app/urls.py" <<EOF
from django.http import JsonResponse
from django.urls import path

def index(_request):
    return JsonResponse({"app": "${app_name}", "framework": "Django", "domain": "${project_domain}"})

urlpatterns = [path("", index)]
EOF
