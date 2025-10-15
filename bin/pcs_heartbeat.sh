#!/data/data/com.termux/files/usr/bin/bash
# PCS — Heartbeat Stabilized Loop

set -euo pipefail
LOG=~/PCS/logs/heartbeat.log
STATUS=~/PCS/status/system.json
INTERVAL=60

echo "[PCS] 💓 Heartbeat started at $(date)" | tee -a "$LOG"

while true; do
  NOW=$(date '+%Y-%m-%d %H:%M:%S')
  CPU=$(top -bn1 | awk '/%cpu/ {print $2}' | head -1 || echo "N/A")
  MEM=$(free -m | awk '/Mem/ {printf "%.1f%%", $3/$2*100}')
  echo "[PCS] 💓 Heartbeat tick $NOW | CPU:$CPU | MEM:$MEM" | tee -a "$LOG"

  # append basic status JSON for live checks
  jq -n --arg time "$NOW" --arg mem "$MEM" --arg cpu "$CPU" \
     '{timestamp:$time, memory:$mem, cpu:$cpu}' > "$STATUS"

  # rotate if log >2M
  if [ $(du -m "$LOG" | cut -f1) -ge 2 ]; then
    mv "$LOG" "$LOG.old"
    echo "[PCS] 🧾 Heartbeat log rotated at $NOW" > "$LOG"
  fi

  sleep "$INTERVAL"
done
