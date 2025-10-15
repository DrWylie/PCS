#!/data/data/com.termux/files/usr/bin/bash
# PCS Hyperindex Smart Deduplication + Consolidation

REMOTE="hyperindex:"               # rclone remote name
TARGET="$REMOTE/Canonical20"       # canonical folder on the remote
LOG="$HOME/PCS/logs/hyperindex_consolidation.log"

echo "=== PCS Hyperindex Consolidation $(date) ===" | tee -a "$LOG"

# Step 1: Smart deduplication (keeps newest files)
rclone dedupe --dedupe-mode newest "$REMOTE" --log-file="$LOG" --log-level INFO

# Step 2: Build canonical merge bundles
echo "Merging files into 20 canonical bundles..." | tee -a "$LOG"
rclone mkdir "$TARGET"

COUNT=0
for DIR in $(rclone lsd "$REMOTE" | awk '{print $5}' | grep -v "Canonical20"); do
  COUNT=$((COUNT+1))
  CANONICAL="$TARGET/canonical_$COUNT.zip"
  echo "Consolidating $DIR -> $CANONICAL" | tee -a "$LOG"
  rclone copyto "$REMOTE/$DIR" "$CANONICAL" --create-empty-src-dirs --progress --log-file="$LOG" --log-level INFO
  if [ $COUNT -ge 20 ]; then break; fi
done

echo "=== Consolidation Complete $(date) ===" | tee -a "$LOG"
