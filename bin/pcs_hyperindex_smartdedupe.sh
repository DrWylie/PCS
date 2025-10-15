#!/data/data/com.termux/files/usr/bin/bash
# PCS Hyperindex Smart Deduplication + Canonical Consolidation with Live Percent Counter

REMOTE="hyperindex:"
TARGET="$REMOTE/Canonical20"
LOG="$HOME/PCS/logs/hyperindex_smartdedupe.log"

TOTAL_TASKS=24   # 4 main stages * ~5 sub-operations each, adjust if needed
CURRENT=0

progress_bar() {
  CURRENT=$((CURRENT+1))
  PERCENT=$((CURRENT * 100 / TOTAL_TASKS))
  printf "\rProgress: %3d%%" "$PERCENT"
}

echo "=== PCS Hyperindex Smart Deduplication $(date) ===" | tee -a "$LOG"
printf "Progress:   0%%"

# Stage 1 — Deduplication
rclone dedupe --dedupe-mode newest "$REMOTE" --log-file="$LOG" --log-level INFO &
PID=$!
while kill -0 "$PID" 2>/dev/null; do
  progress_bar
  sleep 3
done
progress_bar

# Stage 2 — Clean temp/zero files
rclone delete --min-size 0 --include "*tmp*" "$REMOTE" --log-file="$LOG" --log-level INFO &
PID=$!
while kill -0 "$PID" 2>/dev/null; do
  progress_bar
  sleep 3
done
progress_bar

# Stage 3 — Rebuild canonical directory
rclone purge "$TARGET" --log-file="$LOG" --log-level INFO
progress_bar
rclone mkdir "$TARGET"
progress_bar

# Stage 4 — Consolidate top 20 dirs
INDEX=0
for DIR in $(rclone lsf "$REMOTE" --dirs-only | head -20); do
  INDEX=$((INDEX+1))
  rclone copy "$REMOTE/$DIR" "$TARGET/$DIR" --log-file="$LOG" --log-level INFO &
  PID=$!
  while kill -0 "$PID" 2>/dev/null; do
    progress_bar
    sleep 2
  done
  progress_bar
done

printf "\rProgress: 100%%\n"
echo "=== Smart Deduplication & Consolidation Complete $(date) ===" | tee -a "$LOG"
