#!/data/data/com.termux/files/usr/bin/bash
# PCS Master Supervisor Daemon (MSD)
# Oversees all PCS daemons and ensures continuous background operation

CORE_DIR="$HOME/PCS/bin/core_daemons"
DAEMON_DIR="$HOME/PCS/daemons"
LOG_DIR="$HOME/PCS/logs/daemons"
LOG_FILE="$LOG_DIR/master_supervisor.log"
mkdir -p "$LOG_DIR"

# ---------------------------------------------------------------------------
# List of all managed daemons
# ---------------------------------------------------------------------------
DAEMONS=(
  "pcs_pid_registry.sh"
  "pcs_heartbeat_monitor.sh"
  "pcs_resource_monitor.sh"
  "pcs_log_integrator.sh"
  "pcs_autoheal.sh"
  "pcs_autoheal_watchdog.sh"
  "pcs_synthesis_daemon.sh"
)

timestamp() { date '+%Y-%m-%d %H:%M:%S'; }

echo "$(timestamp) [INIT] Master Supervisor Daemon starting" >> "$LOG_FILE"

# ---------------------------------------------------------------------------
# Main supervision loop
# ---------------------------------------------------------------------------
while true; do
  for daemon in "${DAEMONS[@]}"; do
    # Determine daemon path
    if [ -f "$CORE_DIR/$daemon" ]; then
      dpath="$CORE_DIR/$daemon"
    elif [ -f "$DAEMON_DIR/$daemon" ]; then
      dpath="$DAEMON_DIR/$daemon"
    else
      echo "$(timestamp) [ERROR] $daemon not found" >> "$LOG_FILE"
      continue
    fi

    dname=$(basename "$daemon" .sh)
    pidfile="$LOG_DIR/${dname}.pid"

    # -----------------------------------------------------------------------
    # Launch or restart daemons as required
    # -----------------------------------------------------------------------
    if [ ! -f "$pidfile" ]; then
      echo "$(timestamp) [START] Launching $dname" >> "$LOG_FILE"
      bash "$dpath" & disown
      newpid=$!
      echo "$dname:$newpid" > "$pidfile"
      echo "$(timestamp) [REGISTER] $dname PID=$newpid" >> "$LOG_FILE"
    else
      pid=$(cut -d':' -f2 "$pidfile")
      if ! ps -p "$pid" > /dev/null 2>&1; then
        echo "$(timestamp) [RESTART] $dname process missing, restarting..." >> "$LOG_FILE"
        bash "$dpath" & disown
        newpid=$!
        echo "$dname:$newpid" > "$pidfile"
        echo "$(timestamp) [UPDATED] $dname restarted PID=$newpid" >> "$LOG_FILE"
      else
        echo "$(timestamp) [OK] $dname running (PID $pid)" >> "$LOG_FILE"
      fi
    fi
  done

  # -------------------------------------------------------------------------
  # Trim master log to last 1000 lines to prevent overgrowth
  # -------------------------------------------------------------------------
  linecount=$(wc -l < "$LOG_FILE")
  if [ "$linecount" -gt 1000 ]; then
    tail -n 1000 "$LOG_FILE" > "$LOG_FILE.tmp" && mv "$LOG_FILE.tmp" "$LOG_FILE"
    echo "$(timestamp) [TRIM] Log reduced to last 1000 lines" >> "$LOG_FILE"
  fi

  sleep 120   # Check every 2 minutes
done
