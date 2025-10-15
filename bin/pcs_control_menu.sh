#!/data/data/com.termux/files/usr/bin/bash
# PCS Command Interface
# Unified menu to manage all PCS daemons, watchdogs, and orchestrators

DAEMON_DIR="$HOME/PCS/daemons"
LOG_DIR="$HOME/PCS/logs/daemons"
timestamp(){ date '+%Y-%m-%d %H:%M:%S'; }

menu() {
  clear
  echo "=============================================================="
  echo "🧭 PHOENIX CRYSTAL SYSTEMS — COMMAND INTERFACE"
  echo "=============================================================="
  echo "📅 $(timestamp)"
  echo
  echo "1) List active daemons"
  echo "2) Start all"
  echo "3) Stop all"
  echo "4) Restart all"
  echo "5) View daemon logs"
  echo "6) Tail a specific log"
  echo "7) Exit"
  echo "=============================================================="
  read -p "Select option: " opt

  case $opt in
    1)
      echo "--------------------------------------------------------------"
      echo "[ACTIVE PCS PROCESSES]"
      ps -A | grep pcs_ | grep -v grep
      echo "--------------------------------------------------------------"
      read -p "Press enter to return..." ;;
    2)
      echo "--------------------------------------------------------------"
      echo "[STARTING ALL DAEMONS]"
      for f in "$DAEMON_DIR"/*.sh; do
        name=$(basename "$f")
        if ! pgrep -f "$name" >/dev/null; then
          bash "$f" > "$LOG_DIR/${name%.sh}.log" 2>&1 & disown
          echo "$(timestamp) [STARTED] $name"
        else
          echo "$(timestamp) [SKIP] $name already running"
        fi
      done
      read -p "Press enter to return..." ;;
    3)
      echo "--------------------------------------------------------------"
      echo "[STOPPING ALL DAEMONS]"
      pkill -f "$DAEMON_DIR"
      echo "$(timestamp) [STOPPED] All PCS daemons halted"
      read -p "Press enter to return..." ;;
    4)
      echo "--------------------------------------------------------------"
      echo "[RESTARTING ALL DAEMONS]"
      pkill -f "$DAEMON_DIR"
      sleep 3
      for f in "$DAEMON_DIR"/*.sh; do
        bash "$f" > "$LOG_DIR/$(basename "$f" .sh).log" 2>&1 & disown
        echo "$(timestamp) [RESTARTED] $(basename "$f")"
      done
      read -p "Press enter to return..." ;;
    5)
      echo "--------------------------------------------------------------"
      echo "[AVAILABLE LOGS]"
      ls "$LOG_DIR"
      read -p "Press enter to return..." ;;
    6)
      echo "--------------------------------------------------------------"
      echo "[TAIL LOG]"
      read -p "Enter log filename (no path): " file
      tail -n 25 -f "$LOG_DIR/$file"
      ;;
    7)
      clear; exit 0 ;;
    *)
      echo "Invalid option"; sleep 1 ;;
  esac
}

while true; do menu; done
