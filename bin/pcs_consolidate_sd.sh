#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

#!/data/data/com.termux/files/usr/bin/bash
# PCS SD Card Consolidation Script
SD_DIR="/storage/emulated/0/PCS"
LOG_DIR="$HOME/PCS/logs"
mkdir -p "$LOG_DIR"

echo "[PCS] Consolidating SD card: $SD_DIR" | tee -a "$LOG_DIR/sd_consolidate.log"

# Normalize folder names
find "$SD_DIR" -depth -name "* *" | while read -r f; do
  newf="$(echo "$f" | tr ' ' '_')"
  [ "$f" != "$newf" ] && mv -v "$f" "$newf" | tee -a "$LOG_DIR/sd_consolidate.log"
done

# Merge duplicate dirs
for d in $(find "$SD_DIR" -maxdepth 1 -type d); do
  base="$(basename "$d" | tr 'A-Z' 'a-z')"
  match=$(find "$SD_DIR" -maxdepth 1 -type d -iname "$base" | head -1)
  if [ -n "$match" ] && [ "$match" != "$d" ]; then
    echo "[PCS] Merging $d into $match" | tee -a "$LOG_DIR/sd_consolidate.log"
    rsync -a "$d"/ "$match"/
    rm -rf "$d"
  fi
done

# Deduplicate files
fdupes -rN "$SD_DIR" >> "$LOG_DIR/sd_consolidate.log" 2>/dev/null

echo "[PCS] SD card consolidation complete." | tee -a "$LOG_DIR/sd_consolidate.log"

# === BEGIN BODY ===

# === END BODY ===
