#!/data/data/com.termux/files/usr/bin/bash
# PCS — Automated Backup and Upload

BACKUP_NAME="PCS_Backup_$(date +%F_%H-%M-%S).tar.gz"
BACKUP_DIR=~/PCS/backups
RCLONE_REMOTE="Unified-Hyperindex"
RCLONE_PATH="/PCS/system_backups"

mkdir -p "$BACKUP_DIR"

echo "[+] Creating compressed system archive..."
tar --exclude='~/PCS/backups' -czf "$BACKUP_DIR/$BACKUP_NAME" ~/PCS

echo "[+] Uploading to $RCLONE_REMOTE..."
rclone move "$BACKUP_DIR/$BACKUP_NAME" "$RCLONE_REMOTE:$RCLONE_PATH" --progress

echo "[+] Backup complete."
