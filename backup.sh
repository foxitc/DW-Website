#!/bin/bash
# DW Roofing - Backup Script
# Run daily via cron: 0 2 * * * /var/www/dw-roofing/backup.sh

set -e

# Configuration
APP_NAME="dw-roofing"
APP_DIR="/var/www/dw-roofing"
BACKUP_DIR="/var/backups/dw-roofing"
GITHUB_REPO="fox-itc/dw-roofing-website"
DATE=$(date +%Y-%m-%d_%H%M%S)
RETENTION_DAYS=30

# Create backup directory if it doesn't exist
mkdir -p "$BACKUP_DIR"

# Create backup archive (excluding venv and __pycache__)
echo "Creating backup archive..."
tar --exclude='venv' \
    --exclude='__pycache__' \
    --exclude='*.pyc' \
    --exclude='.env' \
    -czf "$BACKUP_DIR/${APP_NAME}_${DATE}.tar.gz" \
    -C "$(dirname $APP_DIR)" \
    "$(basename $APP_DIR)"

# Remove old backups (older than retention period)
echo "Cleaning old backups..."
find "$BACKUP_DIR" -name "${APP_NAME}_*.tar.gz" -mtime +$RETENTION_DAYS -delete

# Push to GitHub (if configured)
if [ -d "$APP_DIR/.git" ]; then
    echo "Pushing to GitHub..."
    cd "$APP_DIR"
    git add -A
    git diff-index --quiet HEAD || git commit -m "Automated backup: $DATE"
    git push origin main 2>/dev/null || echo "GitHub push skipped (no changes or auth needed)"
fi

echo "Backup completed: $BACKUP_DIR/${APP_NAME}_${DATE}.tar.gz"

# List recent backups
echo ""
echo "Recent backups:"
ls -lht "$BACKUP_DIR" | head -6
