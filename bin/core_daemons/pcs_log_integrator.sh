#!/data/data/com.termux/files/usr/bin/bash
# PCS Log Integration Daemon
# Consolidates all daemon logs into one unified system feed

LOG_DIR="$HOME/PCS/logs/daemons"
MASTER_LOG="$LOG_DIR/pcs_system_status.log"
mkdir -p "$LOG_DIR"

timestamp() { date '+%Y-%m-%d %H:%M:%S'; }

echo "$(timestamp) [INIT] Log Integration Daemon started" >> "$MASTER_LOG"

while true; do
  # Merge all .log files into master (except itself)
  find "$LOG_DIR" -type f -name "*.log" ! -name "$(basename $MASTER_LOG)" -print0 | while IFS= read -r -d '' file; do
    echo "$(timestamp) [MERGE] $file → $MASTER_LOG" >> "$MASTER_LOG"
    tail -n 25 "$file" >> "$MASTER_LOG"
    echo "------------------------------------------------------------" >> "$MASTER_LOG"
  done

  # Trim master log to last 1000 lines for size control
  linecount=$(wc -l < "$MASTER_LOG")
  if [ "$linecount" -gt 1000 ]; then
    tail -n 1000 "$MASTER_LOG" > "$MASTER_LOG.tmp" && mv "$MASTER_LOG.tmp" "$MASTER_LOG"
    echo "$(timestamp) [TRIM] Master log pruned to 1000 lines" >> "$MASTER_LOG"
  fi

  sleep 300  # run every 5 minutes
done
