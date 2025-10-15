#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# Termux-wide deduplication
# Keeps most complete (largest), else newest

BASE="$HOME"
LOG="$HOME/PCS/logs/dedupe.log"
TMP_HASHES=$(mktemp)

echo "[PCS] Scanning files under $BASE ..." | tee "$LOG"
find "$BASE" -type f -print0 | while IFS= read -r -d '' file; do
    hash=$(sha256sum "$file" | awk '{print $1}')
    size=$(stat -c %s "$file")
    mtime=$(stat -c %Y "$file")
    echo "$hash|$size|$mtime|$file"
done | sort -t'|' -k1,1 -k2,2nr -k3,3nr > "$TMP_HASHES"

echo "[PCS] Removing duplicates (keep largest, else newest)..." | tee -a "$LOG"

last_hash=""
keep_file=""
keep_size=0
keep_mtime=0

while IFS="|" read -r hash size mtime file; do
    if [ "$hash" = "$last_hash" ]; then
        echo "[DEL] $file" | tee -a "$LOG"
        rm -f "$file"
    else
        keep_file="$file"
        keep_size=$size
        keep_mtime=$mtime
        last_hash="$hash"
    fi
done < "$TMP_HASHES"

rm -f "$TMP_HASHES"
echo "[PCS] Deduplication finished. Log saved at $LOG"

# === BEGIN BODY ===

# === END BODY ===
