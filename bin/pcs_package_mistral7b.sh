#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS — Package Setup for Mistral7B Genesis Model
# Creates a full local repo of raw ingredients: weights, source, build, configs

BASE="$HOME/PCS/brain/models/Mistral7B"

echo "=== Setting up Mistral7B package repo at $BASE ==="

# Create structure
mkdir -p "$BASE"/{weights,source,build/bin,configs,docs,logs}

# Placeholders
echo "Drop mistral-7b-instruct-v0.2.*.gguf weights here (Q4, Q5, Q8, etc.)" > "$BASE/weights/README.txt"
echo "Clone llama.cpp here: git clone https://github.com/ggerganov/llama.cpp ." > "$BASE/source/README.txt"
echo "Build outputs go here after cmake .. && cmake --build . -j" > "$BASE/build/README.txt"
echo "Runtime logs will appear here." > "$BASE/logs/README.txt"

# Default configs
cat > "$BASE/configs/mistral7b_boot.json" <<EOF
{
  "model": "weights/mistral-7b-instruct-v0.2.Q4_K_M.gguf",
  "ctx_size": 4096,
  "threads": 4,
  "prompt": "Phoenix online. You are the central brain of PCS."
}
EOF

cat > "$BASE/configs/phoenix_persona.conf" <<EOF
# Phoenix persona config for Mistral7B
MODEL=\$HOME/PCS/brain/models/Mistral7B/weights/mistral-7b-instruct-v0.2.Q4_K_M.gguf
EXEC=\$HOME/PCS/brain/models/Mistral7B/build/bin/llama-cli
EOF

# Docs
cat > "$BASE/docs/README.txt" <<EOF
Mistral7B PCS Genesis Package
-----------------------------
This folder contains everything needed to run Mistral7B offline as part of PCS:
- weights/: GGUF quantized weights (Q4, Q5, Q8)
- source/: llama.cpp source snapshot
- build/: compiled binaries for Termux ARM64
- configs/: runtime configs for Phoenix and other personas
- docs/: notes and metadata
- logs/: runtime logs

Once populated, this package allows Phoenix (or other AI personas) to boot directly without re-downloading.
EOF

echo "✅ Mistral7B package repo initialized."

# === BEGIN BODY ===

# === END BODY ===
