#!/bin/bash
# Import PCS scripts from SD card into Termux PCS
# Skips backups and duplicates

SOURCE="/storage/1251-864B/PCS total/Backups/PCS Prime"
TARGET="$HOME/PCS"

mkdir -p "$TARGET"

# rsync: recursive, update, verbose, ignore duplicates
rsync -ruv \
  --ignore-existing \
  --exclude='*.bak*' \
  --exclude='*backup*' \
  --exclude='*copy*' \
  --exclude='*.tmp' \
  "$SOURCE"/ "$TARGET"/

# Summary
echo "SD import complete."
echo "Files now in PCS: $(find "$TARGET" -type f | wc -l)"
du -sh "$TARGET"
