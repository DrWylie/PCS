#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS Sync + Deduplication Script
# Copies from /storage/emulated/0/PCS → ~/PCS
# Excludes tar.gz archives and .log files
# Keeps largest or newest file on conflicts
# Logs actions to ~/PCS/logs/pcs_dedup.log

SRC="/storage/emulated/0/PCS"
DEST="$HOME/PCS"
LOG="$DEST/logs/pcs_dedup.log"

mkdir -p "$DEST/logs"

echo "=== PCS Sync Started $(date) ===" >> "$LOG"

# First, remove .log files from source to avoid copying
find "$SRC" -type f -name "*.log" -exec rm -f {} \;

# Initial copy (excluding archives and logs)
rsync -avh \
  --ignore-existing \
  --exclude="*.tar.gz" \
  --exclude="*.tgz" \
  --exclude="*.log" \
  "$SRC"/ "$DEST"/ >> "$LOG" 2>&1

echo "[INFO] Initial copy done (excluding archives and logs)" >> "$LOG"

# Handle duplicates
find "$SRC" -type f ! -name "*.tar.gz" ! -name "*.tgz" ! -name "*.log" | while read -r FILE; do
  REL="${FILE#$SRC/}"
  TARGET="$DEST/$REL"

  if [ -f "$TARGET" ]; then
    SRC_SIZE=$(stat -c%s "$FILE")
    DEST_SIZE=$(stat -c%s "$TARGET")
    SRC_DATE=$(stat -c%Y "$FILE")
    DEST_DATE=$(stat -c%Y "$TARGET")

    if [ "$SRC_SIZE" -gt "$DEST_SIZE" ]; then
      cp -f "$FILE" "$TARGET"
      echo "[REPLACED: Larger] $REL" >> "$LOG"
    elif [ "$SRC_SIZE" -eq "$DEST_SIZE" ] && [ "$SRC_DATE" -gt "$DEST_DATE" ]; then
      cp -f "$FILE" "$TARGET"
      echo "[REPLACED: Newer] $REL" >> "$LOG"
    else
      echo "[KEPT: Existing] $REL" >> "$LOG"
    fi
  else
    mkdir -p "$(dirname "$TARGET")"
    cp "$FILE" "$TARGET"
    echo "[COPIED: New] $REL" >> "$LOG"
  fi
done

echo "=== PCS Sync Complete $(date) ===" >> "$LOG"

# === BEGIN BODY ===

# === END BODY ===
