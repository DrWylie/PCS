#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# Phoenix Crystal Systems: Validation Script

LOG="$HOME/PCS/logs/validate_$(date +%Y%m%d_%H%M%S).log"
echo "==========================================" | tee -a "$LOG"
echo " PCS Environment Validation - $(date)"     | tee -a "$LOG"
echo "==========================================" | tee -a "$LOG"

# Binaries to check
REQUIRED_CMDS=(bash curl nano git python termux-setup-storage)
PCS_DIRS=(bin logs models data backups scripts docs)

# Function: Check for binary
check_binary() {
  if command -v "$1" &>/dev/null; then
    echo "✓ Found binary: $1" | tee -a "$LOG"
  else
    echo "✗ Missing binary: $1" | tee -a "$LOG"
  fi
}

# Function: Check for directory
check_directory() {
  if [ -d "$HOME/PCS/$1" ]; then
    echo "✓ Directory exists: PCS/$1" | tee -a "$LOG"
  else
    echo "✗ Missing directory: PCS/$1" | tee -a "$LOG"
  fi
}

# 1. Check all required binaries
echo "[*] Checking binaries..." | tee -a "$LOG"
for bin in "${REQUIRED_CMDS[@]}"; do
  check_binary "$bin"
done

# 2. Check PCS folder structure
echo "[*] Checking PCS directories..." | tee -a "$LOG"
for dir in "${PCS_DIRS[@]}"; do
  check_directory "$dir"
done

# 3. Final Status
echo "[✓] PCS Validation Complete" | tee -a "$LOG"

# === BEGIN BODY ===

# === END BODY ===
