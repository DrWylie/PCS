#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# Phoenix Crystal Systems: Runtime Reboot Handler

echo "======================================="
echo "     PCS Runtime Reboot Initiated      "
echo "======================================="

PCS_HOME="$HOME/PCS"
PCS_LOG="$PCS_HOME/logs/reboot_$(date +%Y%m%d_%H%M%S).log"
echo "[*] Reboot log: $PCS_LOG"

# Kill any running PCS processes
echo "[*] Terminating active PCS processes..." | tee -a "$PCS_LOG"
ps aux | grep -E 'pcs_|phoenix_' | grep -v grep | awk '{print $2}' | while read pid; do
    kill -9 "$pid" && echo "   → Killed PID $pid" | tee -a "$PCS_LOG"
done

# Optional: Clear temp/log files
echo "[*] Cleaning up transient logs..." | tee -a "$PCS_LOG"
rm -f "$PCS_HOME"/logs/temp_*.log "$PCS_HOME"/logs/phoenix_temp*.log

# Reset environment
echo "[*] Reloading PCS environment..." | tee -a "$PCS_LOG"
source "$PCS_HOME/bin/pcs_env.sh" 2>/dev/null && echo "   ✓ Environment reloaded" | tee -a "$PCS_LOG"

# Relaunch PCS
echo "[*] Restarting PCS main shell..." | tee -a "$PCS_LOG"
bash "$PCS_HOME/pcs.sh"

echo "[✓] PCS reboot complete." | tee -a "$PCS_LOG"

# === BEGIN BODY ===

# === END BODY ===
