#!/data/data/com.termux/files/usr/bin/bash
# PCS — Watchdog Stabilized Supervisor

set -euo pipefail
LOG=~/PCS/logs/watchdog.log
BIN=~/PCS/bin
CORE_PROCS=('pcs_heartbeat.sh' 'pcs_sync.sh' 'pcs_reassembler.sh')
INTERVAL=30

echo "[PCS] 🐺 Watchdog started at $(date)" | tee -a "$LOG"

while true; do
  for P in "${CORE_PROCS[@]}"; do
    if ! pgrep -f "$P" >/dev/null; then
      echo "[PCS] ⚠️ Restarting $P at $(date)" | tee -a "$LOG"
      nohup "$BIN/$P" >> ~/PCS/logs/${P%.sh}.log 2>&1 &
    fi
  done

  # log rotation
  if [ $(du -m "$LOG" | cut -f1) -ge 2 ]; then
    mv "$LOG" "$LOG.old"
    echo "[PCS] 🧾 Watchdog log rotated $(date)" > "$LOG"
  fi

  sleep "$INTERVAL"
done
