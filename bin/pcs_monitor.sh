#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# Phoenix Crystal Systems: Runtime Monitor

LOG="$HOME/PCS/logs/monitor_$(date +%Y%m%d_%H%M%S).log"
echo "============================================" | tee -a "$LOG"
echo " PCS Runtime Monitor - $(date)"              | tee -a "$LOG"
echo "============================================" | tee -a "$LOG"

# Display basic system info
echo "[*] CPU Info:"       | tee -a "$LOG"
lscpu | head -n 5         | tee -a "$LOG"

echo "[*] Memory Info:"    | tee -a "$LOG"
free -h                   | tee -a "$LOG"

echo "[*] Storage Usage:"  | tee -a "$LOG"
df -h | grep /data        | tee -a "$LOG"

# AI PGI sync cycles
if [ -f "$HOME/PCS/.pgi_cycle" ]; then
    CYCLE=$(cat "$HOME/PCS/.pgi_cycle")
    echo "[*] PGI Sync Cycle: $CYCLE" | tee -a "$LOG"
else
    echo "[*] PGI Cycle: Not Initialized" | tee -a "$LOG"
fi

# Watch PCS log if active
echo "[*] Tailing PCS evolution log (CTRL+C to exit):" | tee -a "$LOG"
tail -f "$HOME/PCS/logs/evolve.nohup.log"

# === BEGIN BODY ===

# === END BODY ===
