#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS — Smart Deduplicator (Safe Copy Mode)
# Pulls newer / more complete files from SD card to Termux PCS without deletion

SRC_DIR="/storage/1251-864B/PCS total/Backups/PCS"
DEST_DIR="$HOME/PCS"
LOG="$HOME/PCS/logs/pcs_smart_deduplicator.log"
mkdir -p "$(dirname "$LOG")"

timestamp() { date +"%Y-%m-%d %H:%M:%S"; }

echo "[$(timestamp)] [PCS:SMART_DEDUP] Begin safe sync from $SRC_DIR → $DEST_DIR" | tee -a "$LOG"

get_score() {
  local f="$1"
  [[ ! -f "$f" ]] && echo 0 && return
  case "$f" in
    *.sh)  grep -E 'function |#!/|echo |if |then |fi|case |esac' "$f" | wc -l ;;
    *.py)  grep -E 'def |class |import |print|return|self' "$f" | wc -l ;;
    *.json|*.log|*.txt) wc -l < "$f" ;;
    *) wc -l < "$f" ;;
  esac
}

compare_file() {
  local src="$1"
  local rel="${src#$SRC_DIR/}"
  local dst="$DEST_DIR/$rel"
  mkdir -p "$(dirname "$dst")"

  # if destination doesn't exist → copy
  if [ ! -f "$dst" ]; then
    echo "[$(timestamp)] [NEW] $rel — importing fresh" | tee -a "$LOG"
    cp "$src" "$dst"
    return
  fi

  local src_hash dst_hash src_score dst_score
  src_hash=$(sha1sum "$src" | cut -d' ' -f1)
  dst_hash=$(sha1sum "$dst" | cut -d' ' -f1)
  if [ "$src_hash" = "$dst_hash" ]; then
    echo "[$(timestamp)] [SKIP] $rel — identical hash" | tee -a "$LOG"
    return
  fi

  src_score=$(get_score "$src")
  dst_score=$(get_score "$dst")
  if (( src_score > dst_score )) || [ "$src" -nt "$dst" ]; then
    echo "[$(timestamp)] [UPGRADE] $rel — SRC ($src_score) newer/more complete" | tee -a "$LOG"
    cp "$src" "$dst"
  else
    echo "[$(timestamp)] [KEEP] $rel — DST ($dst_score) adequate" | tee -a "$LOG"
  fi
}

find "$SRC_DIR" -type f | while read -r f; do
  compare_file "$f"
done

echo "[$(timestamp)] [PCS:SMART_DEDUP] Completed successfully — originals preserved." | tee -a "$LOG"

# === BEGIN BODY ===

# === END BODY ===
