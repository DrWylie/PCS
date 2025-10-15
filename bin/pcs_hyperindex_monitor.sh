#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

# PCS Hyperindex Sync Monitor v3.3
# Tracks Rclone, Ngrok, GitHub, PGI status, throughput, and performs log rotation

LOG="$HOME/PCS/logs/hyperindex_link.log"
PGI_LAST_RUN_FILE="$HOME/PCS/logs/pgi_last_run.txt"
LOG_DIR="$HOME/PCS/logs"

mkdir -p "$LOG_DIR"

echo "=== PCS Hyperindex Sync Monitor ===" | tee -a "$LOG"
echo "$(date): [*] Monitoring Hyperindex sync activity and throughput..." | tee -a "$LOG"

while true; do
  {
    echo ""
    echo "=== Hyperindex Sync Cycle $(date) ==="

    # --- RCLONE STATUS ---
    echo "[RCLONE STATUS]"
    if rclone about "Phoenix Drive:" >/dev/null 2>&1; then
      echo "🟢 Online"
      RCLONE_STATS=$(rclone rc core/stats 2>/dev/null || echo "")
      if [ -n "$RCLONE_STATS" ]; then
        ACTIVE=$(echo "$RCLONE_STATS" | jq '.transferring | length')
        BYTES=$(echo "$RCLONE_STATS" | jq '.bytes')
        SPEED=$(echo "$RCLONE_STATS" | jq '.speed')
        SPEED_MB=$(awk "BEGIN {printf \"%.2f\", $SPEED / 1048576}")
        echo "Active Transfers: $ACTIVE"
        echo "Data Transferred: $BYTES bytes"
        echo "Current Speed: $SPEED_MB MB/s"
        echo -n "Throughput Gauge: ["
        awk -v spd="$SPEED_MB" 'BEGIN {for(i=0;i<int(spd);i++) printf "="; print "]"}'
      else
        echo "No active transfers."
      fi
    else
      echo "🔴 Offline"
    fi
    echo ""

    # --- NGROK STATUS ---
    echo "[NGROK STATUS]"
    if pgrep ngrok >/dev/null 2>&1; then
      echo "🟢 Tunnel Active"
      netstat -tnp 2>/dev/null | grep ngrok || echo "No active ngrok ports"
    else
      echo "🔴 Tunnel Offline"
    fi
    echo ""

    # --- GITHUB STATUS ---
    echo "[GITHUB STATUS]"
    if ping -c 1 github.com >/dev/null 2>&1; then
      echo "🟢 Reachable"
    else
      echo "🔴 Unreachable"
    fi
    git -C "$HOME/PCS" status --short 2>/dev/null || echo "No local repo changes"
    echo ""

    # --- PGI Auto-Integration ---
    PGI_OUT=""
    if [ -x "$HOME/PCS/bin/pcs_pgi_report.sh" ]; then
      PGI_OUT="$($HOME/PCS/bin/pcs_pgi_report.sh)"
      PGI_SCORE=$(echo "$PGI_OUT" | awk -F':' '/^APGI Score/ {print $2}')
      PGI_STAND=$(echo "$PGI_OUT" | awk -F':' '/^Standing/ {print $2}')
      PGI_MINOR=$(echo "$PGI_OUT" | awk -F':' '/^Minor/ {print $2}')
      PGI_MAJOR=$(echo "$PGI_OUT" | awk -F':' '/^Major/ {print $2}')
      PGI_CROSS=$(echo "$PGI_OUT" | awk -F':' '/^Cross-domain/ {print $2}')

      PGI_SCORE=${PGI_SCORE:-NA}
      PGI_STAND=${PGI_STAND:-Unknown}
      PGI_MINOR=${PGI_MINOR:-0}
      PGI_MAJOR=${PGI_MAJOR:-0}
      PGI_CROSS=${PGI_CROSS:-0}

      echo "[PGI] Score=$PGI_SCORE | Standing=$PGI_STAND | Minor=$PGI_MINOR | Major=$PGI_MAJOR | Cross=$PGI_CROSS"
    fi
    echo ""

    # --- PGI Report Daily ---
    CURR_DAY=$(date +%Y-%m-%d)
    LAST_DAY=$(cat "$PGI_LAST_RUN_FILE" 2>/dev/null || echo "")
    if [ "$CURR_DAY" != "$LAST_DAY" ] && [ -n "${PGI_OUT:-}" ]; then
      echo "$PGI_OUT" >> "$LOG"
      echo "$CURR_DAY" > "$PGI_LAST_RUN_FILE"
      echo "[PGI] Full report appended for $CURR_DAY"
    fi

    # --- Log Cleanup ---
    if [ "$(date +%H:%M)" = "00:10" ] && [ -x "$HOME/PCS/bin/pcs_log_cleanup.sh" ]; then
      "$HOME/PCS/bin/pcs_log_cleanup.sh" >> "$HOME/PCS/logs/cleanup.log" 2>&1
    fi

    # --- Log Rotation and Compression ---
    find "$LOG_DIR" -type f -name "hyperindex_link*.log" -mtime +1 -exec gzip -f {} \;
    find "$LOG_DIR" -type f -name "*.gz" -mtime +14 -delete

    echo "=== End Cycle ==="
    echo ""
  } | tee -a "$LOG"

  echo "[SYNC] $(date +%H:%M:%S) | Transfers: ${ACTIVE:-0} | Speed: ${SPEED_MB:-0.00} MB/s | GitHub: $(ping -c1 github.com >/dev/null 2>&1 && echo OK || echo FAIL) | Ngrok: $(pgrep ngrok >/dev/null && echo OK || echo OFF)"

  sleep 300  # Run every 5 minutes
done
