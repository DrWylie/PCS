#!/data/data/com.termux/files/usr/bin/bash
# PCS Smart Deduplication — Progress + Stats Version

TARGET_DIR="${1:-$HOME/PCS}"
TMP_DIR="$HOME/PCS/tmp"
LOG_DIR="$HOME/PCS/logs"
LOG_FILE="$LOG_DIR/pcs_smart_dedupe_$(date +%Y%m%d_%H%M%S).log"

mkdir -p "$TMP_DIR" "$LOG_DIR"

echo "=== PCS Smart Deduplication Run ===" | tee "$LOG_FILE"
echo "Target Directory: $TARGET_DIR" | tee -a "$LOG_FILE"
echo "Started: $(date)" | tee -a "$LOG_FILE"

# Step 1: Build manifest
FILES=($(find "$TARGET_DIR" -type f ! -path "*/logs/*" ! -path "*/.git/*"))
TOTAL=${#FILES[@]}
if [ "$TOTAL" -eq 0 ]; then
  echo "No files found." | tee -a "$LOG_FILE"
  exit 0
fi

COUNT=0
> "$TMP_DIR/all_files_hashes.txt"

# Step 2: Progress bar + hashing
for FILE in "${FILES[@]}"; do
  ((COUNT++))
  PERCENT=$((COUNT * 100 / TOTAL))
  printf "\rHashing files: %3d%%" "$PERCENT"
  sha256sum "$FILE" 2>/dev/null >> "$TMP_DIR/all_files_hashes.txt"
done
echo ""
sort "$TMP_DIR/all_files_hashes.txt" -o "$TMP_DIR/all_files_hashes.txt"

# Step 3: Detect duplicates
awk '{print $1}' "$TMP_DIR/all_files_hashes.txt" | uniq -d > "$TMP_DIR/duplicate_hashes.txt"

# Step 4: Remove duplicates with progress
DUP_TOTAL=$(wc -l < "$TMP_DIR/duplicate_hashes.txt")
if [ "$DUP_TOTAL" -eq 0 ]; then
  echo "No duplicates found." | tee -a "$LOG_FILE"
else
  echo "Processing duplicates..." | tee -a "$LOG_FILE"
  DUP_COUNT=0
  while read -r HASH; do
    [ -z "$HASH" ] && continue
    ((DUP_COUNT++))
    PERCENT=$((DUP_COUNT * 100 / DUP_TOTAL))
    printf "\rDeduplication: %3d%%" "$PERCENT"

    grep "^$HASH" "$TMP_DIR/all_files_hashes.txt" | while read -r LINE; do
      FILE=$(echo "$LINE" | awk '{print $2}')
      [ ! -f "$FILE" ] && continue
      FILE_SIZE=$(stat -c%s "$FILE" 2>/dev/null)
      MOD_TIME=$(stat -c%Y "$FILE" 2>/dev/null)
      echo "$MOD_TIME|$FILE_SIZE|$FILE" >> "$TMP_DIR/dup_candidates.txt"
    done

    if [ -s "$TMP_DIR/dup_candidates.txt" ]; then
      BEST_FILE=$(sort -t"|" -k1,1nr -k2,2nr "$TMP_DIR/dup_candidates.txt" | head -n1 | cut -d"|" -f3)
      grep -v "$BEST_FILE" "$TMP_DIR/dup_candidates.txt" | cut -d"|" -f3 | while read -r OLD_FILE; do
        [ -f "$OLD_FILE" ] || continue
        rm -f "$OLD_FILE"
        echo "Deleted: $OLD_FILE" >> "$LOG_FILE"
      done
    fi
    rm -f "$TMP_DIR/dup_candidates.txt"
  done < "$TMP_DIR/duplicate_hashes.txt"
  echo ""
fi

# Step 5: Collect stats
TOTAL_SIZE=$(du -sh "$TARGET_DIR" | cut -f1)
SCRIPT_COUNT=$(find "$TARGET_DIR" -type f -name "*.sh" | wc -l)
EXE_COUNT=$(find "$TARGET_DIR" -type f -name "*.sh" -executable | wc -l)

echo "Completed: $(date)" | tee -a "$LOG_FILE"
echo "Total Directory Size: $TOTAL_SIZE" | tee -a "$LOG_FILE"
echo "Total Scripts: $SCRIPT_COUNT" | tee -a "$LOG_FILE"
echo "Executable Scripts: $EXE_COUNT" | tee -a "$LOG_FILE"
echo "Log saved to: $LOG_FILE"
