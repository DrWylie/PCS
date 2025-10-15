#!/bin/bash
# PCS Unified Import Script
# Imports unique scripts/files into Termux PCS
# Ignores logs, backups, duplicates, stubs, and placeholders

SOURCE="/storage/1251-864B/PCS total/Backups/PCS Prime"
TARGET="$HOME/PCS"

mkdir -p "$TARGET"

# rsync copy:
# -r  recursive
# -u  update only newer
# -v  verbose
# --ignore-existing skip exact duplicates
# --exclude skip unwanted patterns
rsync -ruv \
  --ignore-existing \
  --exclude='*.log' \
  --exclude='*.bak*' \
  --exclude='*backup*' \
  --exclude='*copy*' \
  --exclude='*.tmp' \
  "$SOURCE"/ "$TARGET"/

# Remove stubs/placeholders:
# (tiny files <1KB or with <5 lines of code)
for f in $(find "$TARGET" -type f -name "*.sh"); do
    size=$(stat -c%s "$f")
    lines=$(grep -vE '^\s*#|^\s*$' "$f" | wc -l)
    if [ "$size" -lt 1024 ] || [ "$lines" -lt 5 ]; then
        echo "Removing stub: $f"
        rm -f "$f"
    fi
done

# Summary
echo "Unified import complete."
echo "Files now in PCS: $(find "$TARGET" -type f | wc -l)"
du -sh "$TARGET"
