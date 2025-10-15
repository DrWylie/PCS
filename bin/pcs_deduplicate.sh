#!/bin/bash
# PCS Deduplication Script
# Finds duplicate files across Termux and removes extras

TARGET="$HOME/PCS"
LOG="$HOME/pcs_dedup.log"

echo "Starting deduplication at $(date)" > "$LOG"

# Find duplicates by checksum, keep first copy, delete extras
find "$TARGET" -type f -print0 | xargs -0 md5sum | \
    sort | uniq -w32 -D | \
    sort | uniq -w32 -d | \
    while read hash file; do
        if [ -f "$file" ]; then
            echo "Duplicate removed: $file" >> "$LOG"
            rm -f "$file"
        fi
    done

echo "Deduplication finished at $(date)" >> "$LOG"

# Report
echo "Deduplication complete."
echo "Remaining files: $(find "$TARGET" -type f | wc -l)"
du -sh "$TARGET"
echo "Details in $LOG"
