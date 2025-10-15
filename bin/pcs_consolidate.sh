#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS Consolidation Script
# Goal: merge duplicates, normalize names, sort into canonical dirs

PCS_DIR="$HOME/PCS"
LOG_DIR="$PCS_DIR/logs"
mkdir -p "$LOG_DIR"

echo "[PCS] Consolidation started: $(date)" | tee -a "$LOG_DIR/consolidate.log"

# --- Step 1: Normalize folder names (spaces → _)
find "$PCS_DIR" -depth -name "* *" | while read -r f; do
  newf="$(echo "$f" | tr ' ' '_')"
  [ "$f" != "$newf" ] && mv -v "$f" "$newf" | tee -a "$LOG_DIR/consolidate.log"
done

# --- Step 2: Merge duplicate dirs (case-insensitive)
for d in $(find "$PCS_DIR" -maxdepth 1 -type d); do
  base="$(basename "$d" | tr 'A-Z' 'a-z')"
  match=$(find "$PCS_DIR" -maxdepth 1 -type d -iname "$base" | head -1)
  if [ -n "$match" ] && [ "$match" != "$d" ]; then
    echo "[PCS] Merging $d into $match" | tee -a "$LOG_DIR/consolidate.log"
    rsync -a "$d"/ "$match"/
    rm -rf "$d"
  fi
done

# --- Step 3: Deduplicate files (checksum, keep newest)
echo "[PCS] Deduplicating files..." | tee -a "$LOG_DIR/consolidate.log"
fdupes -rN "$PCS_DIR" >> "$LOG_DIR/consolidate.log" 2>/dev/null

# --- Step 4: Sort into canonical dirs
declare -A MAP=(
  [scripts]="*.sh"
  [configs]="*.conf *.cfg *.ini"
  [logs]="*.log"
  [assets]="*.png *.jpg *.jpeg *.gif *.mp4 *.wav *.mp3"
)

for folder in "${!MAP[@]}"; do
  mkdir -p "$PCS_DIR/$folder"
  for pattern in ${MAP[$folder]}; do
    find "$PCS_DIR" -type f -iname "$pattern" -not -path "$PCS_DIR/$folder/*" \
      -exec mv -v {} "$PCS_DIR/$folder"/ \; | tee -a "$LOG_DIR/consolidate.log"
  done
done

echo "[PCS] Consolidation complete." | tee -a "$LOG_DIR/consolidate.log"

# === BEGIN BODY ===

# === END BODY ===
