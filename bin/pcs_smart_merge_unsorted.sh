#!/data/data/com.termux/files/usr/bin/bash
# PCS Smart Merge + Logic Comparison for Master Unsorted
# Keeps the most complete version, deletes both temp folders afterward

DIR1="$HOME/PCS/Master unsorted"
DIR2="$HOME/PCS/Master_unsorted"
DEST="$HOME/PCS/merged_unsorted_final"
LOG="$HOME/PCS/logs/pcs_smart_merge_unsorted_$(date +%Y%m%d_%H%M%S).log"

mkdir -p "$DEST"

echo "=== PCS Smart Merge: Master unsorted ===" | tee "$LOG"
echo "Started: $(date)" | tee -a "$LOG"

find "$DIR1" "$DIR2" -type f 2>/dev/null | while read -r FILE; do
  NAME=$(basename "$FILE")
  MATCH1=$(find "$DIR1" -type f -name "$NAME" 2>/dev/null | head -n1)
  MATCH2=$(find "$DIR2" -type f -name "$NAME" 2>/dev/null | head -n1)

  if [ -n "$MATCH1" ] && [ -n "$MATCH2" ]; then
    HASH1=$(sha256sum "$MATCH1" | awk '{print $1}')
    HASH2=$(sha256sum "$MATCH2" | awk '{print $1}')
    if [ "$HASH1" = "$HASH2" ]; then
      cp -n "$MATCH1" "$DEST/"
      echo "Identical: $NAME → kept one copy" | tee -a "$LOG"
    else
      SIZE1=$(stat -c%s "$MATCH1")
      SIZE2=$(stat -c%s "$MATCH2")
      if [ "$SIZE1" -ge "$SIZE2" ]; then
        cp -n "$MATCH1" "$DEST/"
        echo "Kept larger logic file: $MATCH1 ($SIZE1 > $SIZE2)" | tee -a "$LOG"
      else
        cp -n "$MATCH2" "$DEST/"
        echo "Kept larger logic file: $MATCH2 ($SIZE2 > $SIZE1)" | tee -a "$LOG"
      fi
    fi
  elif [ -n "$MATCH1" ]; then
    cp -n "$MATCH1" "$DEST/"
    echo "Unique to DIR1: $MATCH1" | tee -a "$LOG"
  elif [ -n "$MATCH2" ]; then
    cp -n "$MATCH2" "$DEST/"
    echo "Unique to DIR2: $MATCH2" | tee -a "$LOG"
  fi
done

rm -rf "$DIR1" "$DIR2"
mv "$DEST" "$HOME/PCS/Master merged"

echo "Merge complete. Old folders deleted." | tee -a "$LOG"
echo "Final merged directory: ~/PCS/Master merged" | tee -a "$LOG"
echo "Completed: $(date)" | tee -a "$LOG"
