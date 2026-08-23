#!/bin/bash
# Bootstrap a new project from the template: .env, WP files dir, self-signed cert.
set -e

echo "WordPress Docker Template - init"
echo

# 1. .env
if [ -f .env ]; then
    read -p ".env exists. Overwrite? (y/N) " -n 1 -r; echo
    [[ $REPLY =~ ^[Yy]$ ]] && rm .env
fi

if [ ! -f .env ]; then
    cp .env.example .env
    read -p "Project name (e.g. my-wordpress-site): " project_name
    [ -z "$project_name" ] && { echo "Project name required."; exit 1; }

    # macOS + Linux compatible sed
    sed -i.bak "s/PROJECT_NAME=project-name/PROJECT_NAME=$project_name/g; s/COMPOSE_PROJECT_NAME=project-name/COMPOSE_PROJECT_NAME=$project_name/g" .env
    rm .env.bak
    echo "✓ .env created"
fi

# 2. WordPress files dir + logs
source .env
mkdir -p "$PROJECT_NAME/wp-content/logs"
echo "✓ $PROJECT_NAME/ ready"

# 3. Self-signed cert (required for HTTPS vhost)
CERT_DIR=config/apache/certs
if [ ! -f "$CERT_DIR/local-dev.crt" ] || [ ! -f "$CERT_DIR/local-dev.key" ]; then
    echo
    read -p "Generate self-signed SSL cert for localhost? (Y/n) " -n 1 -r; echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        mkdir -p "$CERT_DIR"
        openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
            -keyout "$CERT_DIR/local-dev.key" \
            -out "$CERT_DIR/local-dev.crt" \
            -subj "/C=US/ST=State/L=City/O=Dev/CN=localhost" 2>/dev/null
        echo "✓ SSL cert generated at $CERT_DIR/"
    else
        echo "⚠ HTTPS will fail until you place local-dev.crt and local-dev.key in $CERT_DIR/"
    fi
fi

echo
echo "Done. Next:"
echo "  docker compose up -d"
echo "  Site:       http://localhost:${WP_HTTP_PORT:-8280}  /  https://localhost:${WP_HTTPS_PORT:-8443}"
echo "  phpMyAdmin: http://localhost:${PMA_PORT:-8081}"
