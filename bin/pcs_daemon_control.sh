#!/data/data/com.termux/files/usr/bin/bash
# PCS Daemon Control Menu
# Manages all PCS daemons and watchdogs

DAEMON_DIR="$HOME/PCS/daemons"
LOG="$HOME/PCS/logs/daemons/control.log"
mkdir -p "$(dirname "$LOG")"

timestamp(){ date '+%Y-%m-%d %H:%M:%S'; }

DAEMONS=(
  "pcs_autoheal.sh"
  "pcs_autoevolve.sh"
  "pcs_ingest_daemon.sh"
  "pcs_synthesis_daemon.sh"
  "pcs_heartbeat_daemon.sh"
  "pcs_resource_monitor.sh"
  "pcs_log_integrator.sh"
  "pcs_autoheal_watchdog.sh"
  "pcs_master_supervisor_daemon.sh"
)

show_menu(){
  clear
  echo "=================================================================="
  echo "   🧿 PHOENIX CRYSTAL SYSTEMS — DAEMON CONTROL MENU"
  echo "=================================================================="
  echo ""
  echo "1. View daemon status"
  echo "2. Start all daemons"
  echo "3. Stop all daemons"
  echo "4. Restart all daemons"
  echo "5. Tail master log"
  echo "6. Exit"
  echo ""
  read -rp "Select an option: " opt
  case $opt in
    1) status_all ;;
    2) start_all ;;
    3) stop_all ;;
    4) restart_all ;;
    5) tail_log ;;
    6) exit 0 ;;
    *) echo "Invalid choice"; sleep 1 ;;
  esac
}

status_all(){
  echo ""
  echo "🧩 Active Daemon Status — $(timestamp)"
  echo "-------------------------------------------------"
  for d in "${DAEMONS[@]}"; do
    if pgrep -f "$d" >/dev/null 2>&1; then
      pid=$(pgrep -f "$d" | head -n1)
      echo "[RUNNING] $d (PID $pid)"
    else
      echo "[STOPPED] $d"
    fi
  done
  echo ""
  read -rp "Press enter to return..."
}

start_all(){
  echo "$(timestamp) [ACTION] Starting all daemons" >>"$LOG"
  for d in "${DAEMONS[@]}"; do
    if ! pgrep -f "$d" >/dev/null 2>&1; then
      echo "Starting $d..."
      bash "$DAEMON_DIR/$d" &
      sleep 2
    fi
  done
  echo "✅ All daemons launched."
  read -rp "Press enter to return..."
}

stop_all(){
  echo "$(timestamp) [ACTION] Stopping all daemons" >>"$LOG"
  for d in "${DAEMONS[@]}"; do
    pkill -f "$d" 2>/dev/null && echo "Stopped $d"
  done
  echo "🛑 All daemons stopped."
  read -rp "Press enter to return..."
}

restart_all(){
  stop_all
  sleep 3
  start_all
}

tail_log(){
  echo ""
  tail -n 40 -f "$HOME/PCS/logs/daemons/master_supervisor.log"
}

while true; do
  show_menu
done
