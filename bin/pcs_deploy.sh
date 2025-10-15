#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# Phoenix Crystal Systems - Final Deployment Launcher

echo "=========================================="
echo "  PCS Final Deployment Sequence Initiated "
echo "=========================================="

PCS_HOME="$HOME/PCS"
LOG="$PCS_HOME/logs/deploy_$(date +%Y%m%d_%H%M%S).log"
echo "[*] Deployment log: $LOG"

# Link critical scripts to global PCS paths
echo "[*] Linking runtime scripts..." | tee -a "$LOG"
ln -sf "$PCS_HOME/pcs.sh" "$PCS_HOME/bin/pcs"
ln -sf "$PCS_HOME/pcs_chat.sh" "$PCS_HOME/bin/chat"
ln -sf "$PCS_HOME/bin/pcs_reboot.sh" "$PCS_HOME/bin/reboot"
ln -sf "$PCS_HOME/bin/pcs_repair.sh" "$PCS_HOME/bin/repair"
ln -sf "$PCS_HOME/bin/pcs_monitor.sh" "$PCS_HOME/bin/monitor"
ln -sf "$PCS_HOME/bin/pcs_sync.sh" "$PCS_HOME/bin/sync"

# Initialize environment
echo "[*] Sourcing environment variables..." | tee -a "$LOG"
source "$PCS_HOME/bin/pcs_env.sh" 2>/dev/null && echo "   ✓ Environment loaded" | tee -a "$LOG"

# Optionally start main shell
echo "[*] Launching PCS primary interface..." | tee -a "$LOG"
bash "$PCS_HOME/pcs.sh"

echo "[✓] PCS deployment complete." | tee -a "$LOG"

# === BEGIN BODY ===

# === END BODY ===
