#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS — Termux Optimizer Script

LOG="$HOME/PCS/logs/optimize_termux.log"
mkdir -p "$(dirname "$LOG")"

echo "=== PCS Termux Optimizer $(date) ===" | tee -a "$LOG"

# Step 1: Update & install essentials
pkg update -y && pkg upgrade -y
pkg install -y htop tmux neofetch termux-tools termux-exec util-linux git wget curl unzip tar clang cmake

# Step 2: Find the llama-cli binary
LLAMA_BIN=$(find ~/PCS -type f -name "llama-cli" | head -n 1)

# Step 3: Find a GGUF model (Mistral7B preferred)
MODEL_PATH=$(find ~/PCS/brain/models -type f -name "*.gguf" | head -n 1)

# Step 4: Create aliases in ~/.bashrc for easy launch
{
  echo ""
  echo "# === PCS Optimizer Aliases ==="
  echo "alias phoenix-run='taskset -c 4-7 $LLAMA_BIN -m $MODEL_PATH -t 4 -c 1024 --no-warmup'"
  echo "alias phoenix-monitor='htop'"
  echo "alias phoenix-stats='neofetch'"
} >> ~/.bashrc

# Step 5: Reload shell
source ~/.bashrc

echo "✅ Optimization complete!"
echo "➡ Use 'phoenix-run' to start Phoenix with optimized flags"
echo "➡ Use 'phoenix-monitor' to watch performance"
echo "➡ Use 'phoenix-stats' for quick system stats"

# === BEGIN BODY ===

# === END BODY ===
