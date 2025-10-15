#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# Phoenix Crystal Systems: Initial Setup Script

LOG="$HOME/PCS/logs/setup_$(date +%Y%m%d_%H%M%S).log"
mkdir -p "$HOME/PCS/logs"

echo "==========================================" | tee -a "$LOG"
echo " Phoenix Crystal Systems: Setup Routine"    | tee -a "$LOG"
echo "==========================================" | tee -a "$LOG"

# Step 1: Storage permissions
echo "[*] Running termux-setup-storage..." | tee -a "$LOG"
termux-setup-storage

# Step 2: Create directory structure
echo "[*] Creating PCS directories..." | tee -a "$LOG"
mkdir -p ~/PCS/{bin,logs,models,data,backups,scripts,docs}

# Step 3: Touch default env files
echo "[*] Generating env files..." | tee -a "$LOG"
touch ~/PCS/.pcs_env
touch ~/PCS/pcs_config.ini

# Step 4: Validate environment
echo "[*] Validating Termux environment..." | tee -a "$LOG"
command -v bash    && echo "✓ bash OK"    | tee -a "$LOG"
command -v python  && echo "✓ python OK"  | tee -a "$LOG"
command -v curl    && echo "✓ curl OK"    | tee -a "$LOG"
command -v nano    && echo "✓ nano OK"    | tee -a "$LOG"
command -v git     && echo "✓ git OK"     | tee -a "$LOG"

# Step 5: Final message
echo "[✓] PCS setup complete." | tee -a "$LOG"

# === BEGIN BODY ===

# === END BODY ===
