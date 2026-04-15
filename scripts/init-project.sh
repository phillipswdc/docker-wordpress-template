#!/bin/bash

# WordPress Docker Development Environment Setup Script
# This script initializes a new WordPress project from the template

set -e

echo "========================================="
echo "WordPress Docker Setup - Initialization"
echo "========================================="
echo ""

# Check if .env already exists
if [ -f .env ]; then
    read -p ".env file already exists. Do you want to overwrite it? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Keeping existing .env file."
    else
        rm .env
    fi
fi

# Create .env from template if it doesn't exist
if [ ! -f .env ]; then
    echo "Creating .env file from template..."
    cp .env.example .env

    # Prompt for project name
    read -p "Enter your project name (e.g., my-wordpress-site): " project_name

    if [ -z "$project_name" ]; then
        echo "Error: Project name cannot be empty."
        exit 1
    fi

    # Replace PROJECT_NAME in .env
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        sed -i '' "s/PROJECT_NAME=project-name/PROJECT_NAME=$project_name/g" .env
        sed -i '' "s/COMPOSE_PROJECT_NAME=project-name/COMPOSE_PROJECT_NAME=$project_name/g" .env
    else
        # Linux
        sed -i "s/PROJECT_NAME=project-name/PROJECT_NAME=$project_name/g" .env
        sed -i "s/COMPOSE_PROJECT_NAME=project-name/COMPOSE_PROJECT_NAME=$project_name/g" .env
    fi

    # Detect architecture
    ARCH=$(uname -m)
    if [[ "$ARCH" == "arm64" ]]; then
        echo "Detected Apple Silicon (arm64)"
        DOCKER_ARCH="arm64v8"
    else
        echo "Detected Intel/AMD (amd64)"
        DOCKER_ARCH="amd64"
    fi

    if [[ "$OSTYPE" == "darwin"* ]]; then
        sed -i '' "s/ARCH=arm64v8/ARCH=$DOCKER_ARCH/g" .env
    else
        sed -i "s/ARCH=arm64v8/ARCH=$DOCKER_ARCH/g" .env
    fi

    echo "✓ .env file created successfully"
fi

# Create WordPress directory if it doesn't exist
source .env
if [ ! -d "$PROJECT_NAME" ]; then
    echo "Creating WordPress directory: $PROJECT_NAME"
    mkdir -p "$PROJECT_NAME"
    echo "✓ WordPress directory created"
else
    echo "✓ WordPress directory already exists"
fi

# Create logs directory in WordPress
if [ ! -d "$PROJECT_NAME/wp-content/logs" ]; then
    mkdir -p "$PROJECT_NAME/wp-content/logs"
    echo "✓ Logs directory created"
fi

# Check if SSL certificates exist
if [ ! -f "config/apache/certs/local-dev.crt" ] || [ ! -f "config/apache/certs/local-dev.key" ]; then
    echo ""
    echo "WARNING: SSL certificates not found!"
    echo "You need to generate self-signed certificates for local development."
    echo ""
    read -p "Would you like to generate self-signed certificates now? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Generating self-signed SSL certificates..."
        openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
            -keyout config/apache/certs/local-dev.key \
            -out config/apache/certs/local-dev.crt \
            -subj "/C=US/ST=State/L=City/O=Organization/CN=localhost"
        echo "✓ SSL certificates generated"
    else
        echo "Please generate certificates manually and place them in config/apache/certs/"
        echo "  - local-dev.crt"
        echo "  - local-dev.key"
    fi
fi

echo ""
echo "========================================="
echo "Setup Complete!"
echo "========================================="
echo ""
echo "Next steps:"
echo "1. Review and update .env file with your preferred settings"
echo "2. Start the containers: docker-compose up -d"
echo "3. Access WordPress at:"
echo "   - HTTP:  http://localhost:${WP_HTTP_PORT:-8280}"
echo "   - HTTPS: https://localhost:${WP_HTTPS_PORT:-8443}"
echo "   - phpMyAdmin: http://localhost:${PMA_PORT:-8081}"
echo ""
echo "Useful commands:"
echo "  docker-compose up -d          # Start containers"
echo "  docker-compose down           # Stop containers"
echo "  docker-compose logs -f        # View logs"
echo "  docker-compose restart        # Restart all services"
echo ""
