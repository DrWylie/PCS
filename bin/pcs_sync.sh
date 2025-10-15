#!/data/data/com.termux/files/usr/bin/bash
# PCS — Stabilized AutoSync Loop

set -euo pipefail
LOG=~/PCS/logs/sync.log
cd ~/PCS || exit 1

REMOTE=${1:-origin}
BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo main)

echo "[PCS] 🔄 Sync loop started for $REMOTE/$BRANCH at $(date)" | tee -a "$LOG"

while true; do
  NOW=$(date '+%Y-%m-%d %H:%M:%S')

  # check connectivity
  if ! ping -c1 -W2 github.com >/dev/null 2>&1; then
    echo "[PCS] ⚠️ No internet at $NOW — retry next cycle" | tee -a "$LOG"
    sleep 300
    continue
  fi

  # refresh and sync
  git fetch "$REMOTE" "$BRANCH" >/dev/null 2>&1 || true
  git add -A
  git diff --cached --quiet || git commit -m "[PCS] Autosync $NOW"
  git pull --rebase "$REMOTE" "$BRANCH" || echo "[PCS] ⚠️ Merge conflict skipped $NOW" | tee -a "$LOG"
  git push "$REMOTE" "$BRANCH" || echo "[PCS] ⚠️ Push failed $NOW" | tee -a "$LOG"

  # log rotation
  if [ $(du -m "$LOG" | cut -f1) -ge 2 ]; then
    mv "$LOG" "$LOG.old"
    echo "[PCS] 🧾 Sync log rotated $NOW" > "$LOG"
  fi

  sleep 300
done
