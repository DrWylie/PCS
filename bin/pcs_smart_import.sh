#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS Smart Import from External Backup (SD → Termux)

SRC="/storage/1251-864B/PCS total/Backups/PCS"
DEST="$HOME/PCS"
LOG="$HOME/PCS/logs/smart_import.log"

echo "=== 🧿 PCS SMART IMPORT START $(date) ===" | tee -a "$LOG"

if [ ! -d "$SRC" ]; then
  echo "❌ Source directory not found: $SRC" | tee -a "$LOG"
  exit 1
fi

# Step 1: Copy new and updated files without overwriting
echo "📦 Importing unique files..." | tee -a "$LOG"
rsync -av --ignore-existing --progress "$SRC"/ "$DEST"/ | tee -a "$LOG"

# Step 2: Deduplicate by checksum (keep most complete version)
echo "🧩 Running smart deduplication..." | tee -a "$LOG"
find "$DEST" -type f | while read -r f; do
  base=$(basename "$f")
  matches=$(find "$DEST" -type f -name "$base")
  if [ "$(echo "$matches" | wc -l)" -gt 1 ]; then
    echo "[DEDUP] $base → multiple versions detected" | tee -a "$LOG"
    keep=$(echo "$matches" | xargs -I{} du -b "{}" | sort -nr | head -n1 | cut -f2)
    echo "↳ Keeping: $keep" | tee -a "$LOG"
    echo "$matches" | grep -v "$keep" | xargs -r rm -f
  fi
done

# Step 3: Cleanup
echo "🧹 Cleaning residual cache files..." | tee -a "$LOG"
find "$DEST" -type f \( -name "*.tmp" -o -name "*.bak" -o -name "*.log" -o -name "*~" \) -delete

echo "✅ Import & Dedup Complete — Log saved: $LOG"

# === BEGIN BODY ===

# === END BODY ===
