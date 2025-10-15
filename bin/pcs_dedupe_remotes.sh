#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

#!/data/data/com.termux/files/usr/bin/bash
# PCS Remote Deduplication: GitHub, rclone, ngrok configs

PCS_DIR="$HOME/PCS"

echo "[PCS] Starting deduplication for
GitHub, rclone, ngrok"
#!/data/data/com.termux/files/usr/bin/bash
# --- 1. GitHub repo deduplication ---# PCS
# Remote Deduplication: GitHub, rclone, ngrok
# configs
if [ -d "$PCS_DIR/.git" ]; then
PCS_DIR="$HOME/PCS"#!/data/data/com.termux/files/usr/bin/bash
  echo "[PCS] Deduplicating Git repo..."# PCS
  Remote Deduplication: GitHub, rclone, cd
  "$PCS_DIR" || exit 1# ngrok configs git gc
  --prune=now --aggressiveecho "[PCS]
  Starting deduplication for git fsck
  --fullGitHub, rclone, ngrok"
  PCS_DIR="$HOME/PCS"
fi echo "[PCS] Starting deduplication for
GitHub, rclone, ngrok"
# --- 1. GitHub repo deduplication --- --- 1.
# GitHub repo deduplication --- --- 2. rclone
# remotes deduplication ---if [ -d
# "$PCS_DIR/.git" ]; thenif [ -d Requires
# remotes named "gdrive" and "backup" (edit
# to match yours) "$PCS_DIR/.git" ]; then
# echo "[PCS]
for REMOTE in gdrive backup; do Deduplicating
  Git repo..." cd "$PCS_DIR" || exit 1 git gc
  --prune=now --aggressive git fsck --full
  echo "[PCS] Deduplicating Git repo..."fi cd
  "$PCS_DIR" || exit 1 git gc --prune=now
  --aggressive# --- 2. rclone remotes
  deduplication --- git fsck --full# Requires
  remotes named "gdrive" and "backup" (edit
  to match yours) echo "[PCS] Deduplicating
  rclone remote: $REMOTE"fifor REMOTE in
  gdrive backup; do echo "[PCS] Deduplicating
  rclone remote: $REMOTE" rclone dedupe
  --by-size --dedupe-mode newest "$REMOTE:"
  2>/dev/null rclone dedupe --by-size
  --dedupe-mode newest "$REMOTE:"
  2>/dev/nulldone
done# --- 2. rclone remotes deduplication ---
---
# 3. ngrok config cleanup --- Requires
# remotes named "gdrive" and "backup" (edit
# to match
# yours)NGROK_CFG="$HOME/.ngrok2/ngrok.yml"
# --- 3. ngrok config cleanup ---for REMOTE
# in gdrive backup; doif [ -f
NGROK_CFG="$HOME/.ngrok2/ngrok.yml"
  "$NGROK_CFG" ]; then echo "[PCS] Cleaning
  ngrok config..." awk '!a[$0]++'
  "$NGROK_CFG" > "$NGROK_CFG.tmp" && mv
  "$NGROK_CFG.tmp" "$NGROK_CFG" echo "[PCS]
  Deduplicating rclone remote: $REMOTE"fi
  rclone dedupe --by-size --dedupe-mode
  newest "$REMOTE:" 2>/dev/null
if [ -f "$NGROK_CFG" ]; thendoneecho "[PCS]
Remote deduplication complete."
  echo "[PCS] Cleaning ngrok config..."# ---
3. ngrok config cleanup ---
NGROK_CFG="$HOME/.ngrok2/ngrok.yml" if [ -f
"$NGROK_CFG" ]; then
  awk '!a[$0]++' "$NGROK_CFG" >
  "$NGROK_CFG.tmp" && mv "$NGROK_CFG.tmp"
  "$NGROK_CFG" echo "[PCS] Cleaning ngrok
  config..." awk '!a[$0]++' "$NGROK_CFG" >
  "$NGROK_CFG.tmp" && mv "$NGROK_CFG.tmp"
  "$NGROK_CFG"
fifi echo "[PCS] Remote deduplication
complete."
echo "[PCS] Remote deduplication complete."

# === BEGIN BODY ===

# === END BODY ===
