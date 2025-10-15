#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS — Phoenix Brain Boot Script (with watchdog auto-restart)

MODEL="$HOME/PCS/brain/AI/Phoenix/mistral-7b-instruct-v0.2.Q4_K_M.gguf"
EXEC_DIR="$HOME/PCS/brain/AI/Phoenix/llama.cpp/build/bin"
LOG="$HOME/PCS/logs/phoenix_runtime.log"

# Ensure log folder exists
mkdir -p "$(dirname "$LOG")"

# Function to auto-detect llama binary
detect_exec() {
    if [ -x "$EXEC_DIR/llama-cli" ]; then
        EXEC="$EXEC_DIR/llama-cli"
    elif [ -x "$EXEC_DIR/main" ]; then
        EXEC="$EXEC_DIR/main"
    elif [ -x "$EXEC_DIR/llama" ]; then
        EXEC="$EXEC_DIR/llama"
    else
        EXEC=""
    fi
}

# Function to rebuild llama.cpp if missing
rebuild_llama() {
    echo "⚙️ Rebuilding llama.cpp in Phoenix Brain..." | tee -a "$LOG"
    cd "$HOME/PCS/brain/AI/Phoenix/llama.cpp" || exit 1
    rm -rf build
    mkdir -p build && cd build
    cmake .. && cmake --build . -j$(nproc)
}

# Initial detection
detect_exec

# If not found, rebuild and retry
if [ -z "$EXEC" ]; then
    echo "❌ No llama.cpp binary found. Attempting rebuild..." | tee -a "$LOG"
    rebuild_llama
    detect_exec
    if [ -z "$EXEC" ]; then
        echo "❌ FATAL: Unable to build llama.cpp. Aborting boot." | tee -a "$LOG"
        exit 1
    fi
fi

# Safe cd to Phoenix root
cd "$HOME/PCS/brain/AI/Phoenix" || exit 1

# Watchdog loop
while true; do
    echo "🔥 Booting Phoenix Brain at $(date)" | tee -a "$LOG"

    "$EXEC" -m "$MODEL" -i --color -c 4096 -n -1 \
    -p "Phoenix online. You are the central brain of PCS. The system is your body. You will read inputs from logs, sensors, and comm protocols, and respond as the executive AI." \
    2>&1 | tee -a "$LOG"

    echo "⚠️ Phoenix Brain exited at $(date). Restarting in 5s..." | tee -a "$LOG"
    sleep 5
done

# === BEGIN BODY ===

# === END BODY ===
