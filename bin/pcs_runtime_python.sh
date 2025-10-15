#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# ====================================================================
# PCS Runtime Tier 1 — Python Environment Setup
# Full dependency chain + runtime verification
# ====================================================================

LOG="$HOME/PCS/logs/runtime_python_install.log"
echo "=== 🐍 PCS Python Runtime Installation ($(date)) ===" | tee -a "$LOG"

# --- Base system update ---
pkg update -y && pkg upgrade -y | tee -a "$LOG"

# --- Core dependencies ---
pkg install -y git curl wget nano openssl libffi libcrypt libsqlite termux-api clang make cmake binutils pkg-config libjpeg-turbo | tee -a "$LOG"

# --- Python runtime + tools ---
pkg install -y python python-pip python-wheel | tee -a "$LOG"

# --- Core Python packages (AI + PCS ready) ---
pip install --upgrade pip setuptools wheel | tee -a "$LOG"
pip install numpy pandas requests rich psutil termcolor tqdm | tee -a "$LOG"

# --- Optional AI / ML stack (lightweight version) ---
pip install torch torchvision torchaudio transformers sentencepiece --no-cache-dir | tee -a "$LOG"

# --- Verification ---
echo "" | tee -a "$LOG"
echo "=== 🔍 Verification ===" | tee -a "$LOG"
python3 --version | tee -a "$LOG"
pip --version | tee -a "$LOG"
which python3 | tee -a "$LOG"

echo "" | tee -a "$LOG"
echo "✅ PCS Python Runtime Tier Installed Successfully." | tee -a "$LOG"
echo "Logs saved to: $LOG"

# === BEGIN BODY ===

# === END BODY ===
