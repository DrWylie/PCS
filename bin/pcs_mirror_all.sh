#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS Mirror Sync: SD -> Termux -> GitHub, rclone, ngrok

SD_DIR="/storage/emulated/0/PCS"
PCS_DIR="$HOME/PCS"
LOG_DIR="$PCS_DIR/logs"
mkdir -p "$LOG_DIR"

echo "[PCS] Mirror sync started: $(date)" | tee -a "$LOG_DIR/mirror.log"

# 1. Sync SD -> Termux PCS
echo "[PCS] Syncing SD card to Termux PCS..." | tee -a "$LOG_DIR/mirror.log"
rsync -av --delete "$SD_DIR"/ "$PCS_DIR"/ | tee -a "$LOG_DIR/mirror.log"

# 2. Push to GitHub
if [ -d "$PCS_DIR/.git" ]; then
  cd "$PCS_DIR" || exit 1
  git add .
  git commit -m "PCS mirror update $(date)" || true
  git push origin main | tee -a "$LOG_DIR/mirror.log"
fi

# 3. Push to rclone remotes
for REMOTE in gdrive backup; do
  echo "[PCS] Syncing to rclone remote: $REMOTE" | tee -a "$LOG_DIR/mirror.log"
  rclone sync "$PCS_DIR" "$REMOTE:PCS" --create-empty-src-dirs \
    --log-file "$LOG_DIR/rclone_${REMOTE}_mirror.log" --log-level INFO
done

# 4. Refresh ngrok config (just dedupe lines again)
NGROK_CFG="$HOME/.ngrok2/ngrok.yml"
if [ -f "$NGROK_CFG" ]; then
  awk '!a[$0]++' "$NGROK_CFG" > "$NGROK_CFG.tmp" && mv "$NGROK_CFG.tmp" "$NGROK_CFG"
fi

echo "[PCS] Mirror sync complete." | tee -a "$LOG_DIR/mirror.log"

# === BEGIN BODY ===

# === END BODY ===
