#!/bin/bash
# Import PCS files from phone storage into Termux PCS

SOURCE="/storage/emulated/0/PCS"
TARGET="$HOME/PCS"

mkdir -p "$TARGET"

# Copy only if the file is new or updated, keep unique ones
cp -ru "$SOURCE"/* "$TARGET"/

# Report
echo "Import complete."
echo "Files in PCS: $(find "$TARGET" -type f | wc -l)"
du -sh "$TARGET"
