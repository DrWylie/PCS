#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS Hyperindex Watchdog with Stability Counter + Self-Healing + Rotation + Quarantine

LOG=~/PCS/logs/watchdog_hyperindex_events.log
STABILITY=~/PCS/logs/watchdog_stability.log
MAX_RESTARTS=5       # escalation threshold in 1 hour
INTERVAL=60          # check every 60s
MAX_LINES=500        # keep only last 500 restart timestamps
QUARANTINE_FLAG=~/PCS/logs/HYPERINDEX_QUARANTINE.flag

mkdir -p ~/PCS/logs
[ -f "$LOG" ] || touch "$LOG"
[ -f "$STABILITY" ] || touch "$STABILITY"

while true; do
    # Quarantine check: do nothing until cleared
    if [ -f "$QUARANTINE_FLAG" ]; then
        echo "$(date): [QUARANTINE] Hyperindex watchdog is paused until flag is cleared." | tee -a "$LOG"
        sleep $INTERVAL
        continue
    fi

    if ! pgrep -f pcs_hyperindex_monitor.sh > /dev/null; then
        echo "$(date): [ALERT] Hyperindex monitor crashed, restarting..." | tee -a "$LOG"
        nohup ~/PCS/bin/pcs_hyperindex_monitor.sh >> ~/PCS/logs/hyperindex.nohup.log 2>&1 &

        # Record restart timestamp
        echo "$(date +%s)" >> "$STABILITY"

        # Trim stability log
        if [ $(wc -l < "$STABILITY") -gt $MAX_LINES ]; then
            tail -n $MAX_LINES "$STABILITY" > "$STABILITY.tmp"
            mv "$STABILITY.tmp" "$STABILITY"
        fi
    fi

    # Restart frequency analysis
    NOW=$(date +%s)
    ONE_HOUR_AGO=$((NOW - 3600))
    RESTARTS=$(awk -v limit=$ONE_HOUR_AGO '$1 > limit' "$STABILITY" | wc -l)

    if [ "$RESTARTS" -gt "$MAX_RESTARTS" ]; then
        echo "$(date): [ESCALATION] $RESTARTS restarts in last hour, entering quarantine mode!" | tee -a "$LOG"
        touch "$QUARANTINE_FLAG"
        exit 1
    fi

    sleep $INTERVAL
done

# === BEGIN BODY ===

# === END BODY ===
