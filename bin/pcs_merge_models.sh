#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS Model Merger — unify Ollama + Whisper into Phoenix AI model stack

echo "=============================================="
echo "🧠 PHOENIX CRYSTAL SYSTEMS — MODEL MERGE TASK"
echo "=============================================="
echo ""

PHOENIX_DIR="$HOME/PCS/brain/AI/Phoenix/source/models"
MERGE_LOG="$HOME/PCS/logs/model_merge.log"
mkdir -p "$PHOENIX_DIR" "$HOME/PCS/logs"

echo "[+] Preparing destination directories..." | tee -a "$MERGE_LOG"
mkdir -p "$PHOENIX_DIR/ollama" "$PHOENIX_DIR/whisper"

echo "[+] Searching for existing Ollama & Whisper folders..." | tee -a "$MERGE_LOG"
OLLAMA_SRC=$(find "$HOME/PCS" -type d -iname "ollama" | head -n 1)
WHISPER_SRC=$(find "$HOME/PCS" -type d -iname "whisper.cpp" | head -n 1)

if [ -n "$OLLAMA_SRC" ]; then
  echo "[+] Moving Ollama from: $OLLAMA_SRC" | tee -a "$MERGE_LOG"
  mv "$OLLAMA_SRC"/* "$PHOENIX_DIR/ollama/" 2>/dev/null
  rm -rf "$OLLAMA_SRC"
else
  echo "[!] Ollama source not found." | tee -a "$MERGE_LOG"
fi

if [ -n "$WHISPER_SRC" ]; then
  echo "[+] Moving Whisper from: $WHISPER_SRC" | tee -a "$MERGE_LOG"
  mv "$WHISPER_SRC"/* "$PHOENIX_DIR/whisper/" 2>/dev/null
  rm -rf "$WHISPER_SRC"
else
  echo "[!] Whisper source not found." | tee -a "$MERGE_LOG"
fi

echo "[+] Applying permissions & cleanup..." | tee -a "$MERGE_LOG"
chmod -R 755 "$PHOENIX_DIR"
find "$PHOENIX_DIR" -type f -name "*.tmp" -delete
find "$PHOENIX_DIR" -type f -empty -delete

echo "[+] Running deduplication..." | tee -a "$MERGE_LOG"
find "$PHOENIX_DIR" -type f -exec md5sum {} \; | sort | uniq -w32 -dD | awk '{print $2}' | xargs -r rm -v | tee -a "$MERGE_LOG"

echo "[+] Defragging and finalizing model tree..." | tee -a "$MERGE_LOG"
termux-fix-shebang "$PHOENIX_DIR"/*.sh 2>/dev/null
du -sh "$PHOENIX_DIR" | tee -a "$MERGE_LOG"

echo ""
echo "✅ Merge complete — Ollama + Whisper integrated under Phoenix."
echo "📁 Location: $PHOENIX_DIR"

# === BEGIN BODY ===

# === END BODY ===
