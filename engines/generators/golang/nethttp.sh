#!/usr/bin/env bash
set -euo pipefail

app_name="${PROJECT_APP_NAME:-app}"
project_dir="${PROJECT_DIR:?PROJECT_DIR is required}"
project_port="${PROJECT_PORT:-8080}"
project_domain="${PROJECT_DOMAIN:-localhost}"

mkdir -p "$project_dir"

cat > "${project_dir}/go.mod" <<EOF
module ${app_name}

go 1.22
EOF

cat > "${project_dir}/main.go" <<EOF
package main

import (
	"encoding/json"
	"log"
	"net/http"
	"os"
)

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = "${project_port}"
	}

	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(map[string]string{
			"app":       "${app_name}",
			"framework": "net/http",
			"domain":    "${project_domain}",
		})
	})

	log.Fatal(http.ListenAndServe("0.0.0.0:"+port, nil))
}
EOF
