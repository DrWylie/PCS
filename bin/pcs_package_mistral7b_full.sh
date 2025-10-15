#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS — Full Genesis Package Setup for Mistral7B

BASE="$HOME/PCS/brain/models/Mistral7B"

echo "=== PCS: Setting up Mistral7B Genesis package at $BASE ==="

# Create structure
mkdir -p "$BASE"/{weights,source,build/bin,configs,docs,logs}

# ------------------------------
# Step 1: Download weights
# ------------------------------
echo "📥 Downloading Mistral7B Q4_K_M weight..."
cd "$BASE/weights"
if [ ! -f mistral-7b-instruct-v0.2.Q4_K_M.gguf ]; then
  wget -q --show-progress https://huggingface.co/TheBloke/Mistral-7B-Instruct-v0.2-GGUF/resolve/main/mistral-7b-instruct-v0.2.Q4_K_M.gguf
else
  echo "✅ Weight already exists: mistral-7b-instruct-v0.2.Q4_K_M.gguf"
fi

# ------------------------------
# Step 2: Clone llama.cpp source
# ------------------------------
echo "📥 Cloning llama.cpp..."
if [ ! -d "$BASE/source/.git" ]; then
  git clone https://github.com/ggerganov/llama.cpp "$BASE/source"
else
  echo "✅ llama.cpp already cloned."
fi

# ------------------------------
# Step 3: Build llama.cpp
# ------------------------------
echo "⚙️ Building llama.cpp..."
cd "$BASE"
mkdir -p build
cd build
cmake ../source
cmake --build . -j$(nproc)

# ------------------------------
# Step 4: Add default configs
# ------------------------------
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

# ------------------------------
# Step 5: Docs
# ------------------------------
cat > "$BASE/docs/README.txt" <<EOF
Mistral7B PCS Genesis Package
-----------------------------
This package contains all raw ingredients needed to run Mistral7B offline inside PCS:

- weights/ : Quantized weights (.gguf) Q4_K_M included; add Q5/Q8 as needed
- source/  : llama.cpp source snapshot
- build/   : Compiled binaries for Termux ARM64
- configs/ : Default boot & persona configs
- docs/    : Metadata & usage notes
- logs/    : Runtime logs will appear here

Personas like Phoenix can link here to use this as their Genesis brain.
EOF

echo "✅ Mistral7B Genesis package is ready at $BASE"

# === BEGIN BODY ===

# === END BODY ===
