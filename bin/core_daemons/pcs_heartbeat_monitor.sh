#!/data/data/com.termux/files/usr/bin/bash
# PCS Heartbeat Monitor Daemon
# Checks registered daemons and restarts missing ones

REG_DIR="$HOME/PCS/logs/daemons"
LOG_FILE="$REG_DIR/heartbeat.log"
mkdir -p "$REG_DIR"

timestamp() { date '+%Y-%m-%d %H:%M:%S'; }

while true; do
  for pidfile in "$REG_DIR"/*.pid; do
    [ -e "$pidfile" ] || continue
    name=$(basename "$pidfile" .pid)
    pid=$(cut -d':' -f2 "$pidfile")
    if ps -p "$pid" > /dev/null 2>&1; then
      echo "$(timestamp) [OK] $name (PID $pid) alive" >> "$LOG_FILE"
    else
      echo "$(timestamp) [RESTART] $name not found, restarting..." >> "$LOG_FILE"
      case "$name" in
        AutoEvolve)
          bash ~/PCS/daemons/pcs_autoevolve.sh & 
          ;;
        AutoHeal)
          bash ~/PCS/daemons/pcs_autoheal.sh &
          ;;
        Ingest)
          bash ~/PCS/daemons/pcs_ingestd.sh &
          ;;
        Synthesis)
          bash ~/PCS/daemons/pcs_synthesisd.sh &
          ;;
        *)
          echo "$(timestamp) [WARN] Unknown module: $name" >> "$LOG_FILE"
          ;;
      esac
      newpid=$!
      echo "$name:$newpid" > "$pidfile"
      echo "$(timestamp) [UPDATED] $name restarted as PID $newpid" >> "$LOG_FILE"
    fi
  done
  sleep 60
done
