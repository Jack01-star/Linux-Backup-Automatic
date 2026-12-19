#!/bin/bash

# Configuration
LOCK="/tmp/backup.lock"
SOURCE_DIR="$HOME/Documents"          
BACKUP_DIR="/var/backups/my_backup"    
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="$BACKUP_DIR/backup_$TIMESTAMP.tar.gz"
EMAIL_TARGET="yuvraj1932005@gmail.com"  # <--- Email Variable Added

# 1. Lock file pattern to prevent overlap
if [ -e "$LOCK" ]; then
    echo "$(date): Already running" >&2
    exit 1
fi

touch "$LOCK"
trap 'rm -f "$LOCK"' EXIT

# 2. Create backup destination folder if missing
mkdir -p "$BACKUP_DIR"

# 3. Run backup operation
echo "$(date): Starting backup..."
if tar -czf "$BACKUP_FILE" "$SOURCE_DIR" 2>/dev/null; then
    echo "$(date): Backup completed successfully: $BACKUP_FILE"
    
    # <--- EMAIL FUNCTIONALITY ADDED HERE --->
    SUBJECT="Kali Linux: Backup Successful ✅"
    BODY="Hi Yuvraj,\n\nYour automated backup completed successfully.\nFile: $BACKUP_FILE\nTime: $(date)"
    echo -e "$BODY" | mail -s "$SUBJECT" "$EMAIL_TARGET"

else
    echo "$(date): Backup failed!" >&2
    
    # <--- EMAIL FAILURE ALERT ADDED HERE --->
    SUBJECT="Kali Linux: Backup FAILED ❌"
    BODY="Warning!\n\nYour automated backup failed on $(date).\nPlease check the system status."
    echo -e "$BODY" | mail -s "$SUBJECT" "$EMAIL_TARGET"
    
    exit 1
fi
