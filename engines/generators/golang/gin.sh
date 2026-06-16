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

require github.com/gin-gonic/gin v1.10.0
EOF

cat > "${project_dir}/main.go" <<EOF
package main

import (
	"os"

	"github.com/gin-gonic/gin"
)

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = "${project_port}"
	}

	r := gin.Default()
	r.GET("/", func(c *gin.Context) {
		c.JSON(200, gin.H{
			"app":       "${app_name}",
			"framework": "Gin",
			"domain":    "${project_domain}",
		})
	})

	r.Run("0.0.0.0:" + port)
}
EOF
