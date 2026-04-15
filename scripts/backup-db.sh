#!/bin/bash

# WordPress MySQL Database Backup Script
# Creates timestamped backups of the WordPress database

set -e

# Load environment variables
if [ ! -f .env ]; then
    echo "Error: .env file not found. Please run init-project.sh first."
    exit 1
fi

source .env

# Create backup directory if it doesn't exist
BACKUP_DIR="./backups"
mkdir -p "$BACKUP_DIR"

# Generate timestamp
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="$BACKUP_DIR/${PROJECT_NAME}_${TIMESTAMP}.sql"

echo "========================================="
echo "WordPress Database Backup"
echo "========================================="
echo "Project: $PROJECT_NAME"
echo "Database: $MYSQL_DATABASE"
echo "Backup file: $BACKUP_FILE"
echo ""

# Check if database container is running
if ! docker-compose ps database | grep -q "Up"; then
    echo "Error: Database container is not running."
    echo "Start it with: docker-compose up -d database"
    exit 1
fi

# Create backup
echo "Creating backup..."
docker-compose exec -T database mysqldump \
    -u root \
    -p"$MYSQL_ROOT_PASSWORD" \
    "$MYSQL_DATABASE" > "$BACKUP_FILE"

if [ $? -eq 0 ]; then
    # Get file size
    SIZE=$(du -h "$BACKUP_FILE" | cut -f1)

    echo "✓ Backup created successfully!"
    echo "  File: $BACKUP_FILE"
    echo "  Size: $SIZE"
    echo ""

    # Compress backup
    read -p "Would you like to compress the backup? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Compressing backup..."
        gzip "$BACKUP_FILE"
        COMPRESSED_SIZE=$(du -h "$BACKUP_FILE.gz" | cut -f1)
        echo "✓ Backup compressed!"
        echo "  File: $BACKUP_FILE.gz"
        echo "  Size: $COMPRESSED_SIZE"
    fi

    # List recent backups
    echo ""
    echo "Recent backups:"
    ls -lh "$BACKUP_DIR" | tail -n 5

    # Cleanup old backups (keep last 10)
    echo ""
    BACKUP_COUNT=$(ls -1 "$BACKUP_DIR" | wc -l | tr -d ' ')
    if [ "$BACKUP_COUNT" -gt 10 ]; then
        echo "Cleaning up old backups (keeping last 10)..."
        cd "$BACKUP_DIR"
        ls -t | tail -n +11 | xargs rm -f
        cd ..
        echo "✓ Cleanup complete"
    fi
else
    echo "Error: Backup failed!"
    rm -f "$BACKUP_FILE"
    exit 1
fi

echo ""
echo "========================================="
echo "Backup Complete!"
echo "========================================="
echo ""
echo "To restore this backup:"
echo "  gunzip -c $BACKUP_FILE.gz | docker-compose exec -T database mysql -u root -p$MYSQL_ROOT_PASSWORD $MYSQL_DATABASE"
echo ""
echo "Or if uncompressed:"
echo "  docker-compose exec -T database mysql -u root -p$MYSQL_ROOT_PASSWORD $MYSQL_DATABASE < $BACKUP_FILE"
echo ""
