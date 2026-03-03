#!/bin/bash
# Restore script for Entralinked player and user data

if [ $# -lt 1 ]; then
    echo "Usage: ./restore.sh <backup-file>"
    echo ""
    echo "Available backups:"
    ls -1 /opt/entralinked/backups/
    exit 1
fi

BACKUP_FILE="$1"

if [ ! -f "$BACKUP_FILE" ]; then
    echo "✗ Backup file not found: $BACKUP_FILE"
    exit 1
fi

echo "Restoring from: $BACKUP_FILE"
echo ""
echo "⚠ Warning: This will overwrite existing player and user data!"
read -p "Continue? (yes/no): " -n 3 -r
echo

if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo "Restore cancelled"
    exit 0
fi

# Stop service
echo "Stopping Entralinked service..."
systemctl stop entralinked

# Backup current data
echo "Backing up current data..."
tar -czf /opt/entralinked/backups/pre_restore_$(date +"%Y%m%d_%H%M%S").tar.gz \
    -C /opt/entralinked \
    players users 2>/dev/null

# Restore
echo "Restoring data..."
tar -xzf "$BACKUP_FILE" -C /opt/entralinked

if [ $? -eq 0 ]; then
    echo "✓ Restore completed successfully"
else
    echo "✗ Restore failed"
    systemctl start entralinked
    exit 1
fi

# Start service
echo "Starting Entralinked service..."
systemctl start entralinked

sleep 2

if systemctl is-active --quiet entralinked; then
    echo "✓ Service restarted successfully"
else
    echo "✗ Service failed to start"
    exit 1
fi
