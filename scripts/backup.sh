#!/bin/bash
# Backup script for Entralinked player and user data

BACKUP_DIR="/opt/entralinked/backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_NAME="entralinked_backup_$TIMESTAMP"

echo "Creating backup: $BACKUP_NAME"

# Create backup directory if it doesn't exist
mkdir -p "$BACKUP_DIR"

# Backup players and users
tar -czf "$BACKUP_DIR/$BACKUP_NAME.tar.gz" \
    -C /opt/entralinked \
    players users 2>/dev/null

if [ $? -eq 0 ]; then
    echo "✓ Backup created: $BACKUP_DIR/$BACKUP_NAME.tar.gz"
    ls -lh "$BACKUP_DIR/$BACKUP_NAME.tar.gz"
else
    echo "✗ Backup failed"
    exit 1
fi

# Show recent backups
echo ""
echo "Recent backups:"
ls -lh "$BACKUP_DIR" | tail -5
