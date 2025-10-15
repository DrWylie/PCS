#!/data/data/com.termux/files/usr/bin/bash
# PCS Master Supervisor Orchestrator with AutoMode
# Unified manual + automatic control for all PCS subsystems

LOG="$HOME/PCS/logs/orchestrators/master_supervisor.log"
DAEMON_PATH="$HOME/PCS/daemons"
WATCHDOG_PATH="$HOME/PCS/watchdogs"
ORCH_PATH="$HOME/PCS/orchestrators"
AUTO_INTERVAL=300  # seconds between automatic scans

timestamp(){ date '+%Y-%m-%d %H:%M:%S'; }

echo "$(timestamp) [INIT] Master Supervisor Orchestrator (AutoMode) online" >>"$LOG"

list_all() {
  echo "Daemons:"; ls -1 "$DAEMON_PATH" 2>/dev/null
  echo ""; echo "Watchdogs:"; ls -1 "$WATCHDOG_PATH" 2>/dev/null
  echo ""; echo "Orchestrators:"; ls -1 "$ORCH_PATH" 2>/dev/null
}

start_proc() {
  local target=$1
  if [ "$target" = "all" ]; then
    for dir in "$DAEMON_PATH" "$WATCHDOG_PATH" "$ORCH_PATH"; do
      for file in "$dir"/*.sh 2>/dev/null; do
        [ -f "$file" ] && bash "$file" > "$HOME/PCS/logs/$(basename "${dir}")/$(basename "$file" .sh).log" 2>&1 &
        echo "$(timestamp) [STARTED] $(basename "$file")" >>"$LOG"
      done
    done
  else
    proc=$(find "$HOME/PCS" -type f -name "$target" | head -n 1)
    [ -n "$proc" ] && bash "$proc" > "$HOME/PCS/logs/$(basename "$(dirname "$proc")")/$(basename "$proc" .sh).log" 2>&1 &
    echo "$(timestamp) [STARTED] $target" >>"$LOG"
  fi
}

stop_proc() {
  local target=$1
  if [ "$target" = "all" ]; then
    pkill -f pcs_ || true
    pkill -f watchdog || true
    pkill -f orchestrator || true
    echo "$(timestamp) [STOPPED] All PCS background services" >>"$LOG"
  else
    pkill -f "$target" && echo "$(timestamp) [STOPPED] $target" >>"$LOG"
  fi
}

restart_proc() { stop_proc "$1"; sleep 2; start_proc "$1"; }

auto_mode() {
  echo "$(timestamp) [AUTO] AutoMode active (interval: ${AUTO_INTERVAL}s)" >>"$LOG"
  while true; do
    for dir in "$DAEMON_PATH" "$WATCHDOG_PATH" "$ORCH_PATH"; do
      for file in "$dir"/*.sh 2>/dev/null; do
        name=$(basename "$file")
        if ! pgrep -f "$name" >/dev/null; then
          echo "$(timestamp) [AUTO-RESTART] $name was offline, restarting..." >>"$LOG"
          bash "$file" > "$HOME/PCS/logs/$(basename "${dir}")/${name%.sh}.log" 2>&1 &
        fi
      done
    done
    sleep "$AUTO_INTERVAL"
  done
}

menu() {
  clear
  echo "=================================================================="
  echo "PHOENIX CRYSTAL SYSTEMS — MASTER SUPERVISOR ORCHESTRATOR (AutoMode)"
  echo "=================================================================="
  echo "1) List all processes"
  echo "2) Start process"
  echo "3) Stop process"
  echo "4) Restart process"
  echo "5) Start all"
  echo "6) Stop all"
  echo "7) Restart all"
  echo "8) Enable AutoMode"
  echo "9) Exit"
  echo "=================================================================="
  read -p "Select option: " choice
  case $choice in
    1) list_all ;;
    2) read -p "Enter process name: " n; start_proc "$n" ;;
    3) read -p "Enter process name: " n; stop_proc "$n" ;;
    4) read -p "Enter process name: " n; restart_proc "$n" ;;
    5) start_proc all ;;
    6) stop_proc all ;;
    7) restart_proc all ;;
    8) echo "$(timestamp) [AUTO] Starting AutoMode in background..." >>"$LOG"
       auto_mode & disown ;;
    9) exit 0 ;;
    *) echo "Invalid option." ;;
  esac
}

while true; do menu; done
