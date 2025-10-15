#!/data/data/com.termux/files/usr/bin/bash
# PCS Resource Monitor Daemon
# Monitors CPU, memory, and disk usage for safety

LOG_DIR="$HOME/PCS/logs/daemons"
LOG_FILE="$LOG_DIR/resource_monitor.log"
mkdir -p "$LOG_DIR"

CPU_LIMIT=85        # percent
MEM_LIMIT=90        # percent
DISK_LIMIT=90       # percent
SLEEP_INTERVAL=60   # seconds

timestamp() { date '+%Y-%m-%d %H:%M:%S'; }

while true; do
  CPU=$(top -bn1 | awk '/%cpu/ {print int($2)}' | head -n1)
  [ -z "$CPU" ] && CPU=$(top -bn1 | awk '/CPU:/ {print int($2)}' | head -n1)
  MEM=$(free | awk '/Mem/ {printf "%d", $3/$2*100}')
  DISK=$(df /data/data/com.termux/files | awk 'NR==2 {print int($5)}')

  echo "$(timestamp) CPU=${CPU}% MEM=${MEM}% DISK=${DISK}%" >> "$LOG_FILE"

  if [ "$CPU" -gt "$CPU_LIMIT" ]; then
    echo "$(timestamp) [WARN] CPU usage high ($CPU%)" >> "$LOG_FILE"
  fi
  if [ "$MEM" -gt "$MEM_LIMIT" ]; then
    echo "$(timestamp) [WARN] Memory usage high ($MEM%)" >> "$LOG_FILE"
  fi
  if [ "$DISK" -gt "$DISK_LIMIT" ]; then
    echo "$(timestamp) [WARN] Disk usage high ($DISK%)" >> "$LOG_FILE"
  fi

  sleep "$SLEEP_INTERVAL"
done
