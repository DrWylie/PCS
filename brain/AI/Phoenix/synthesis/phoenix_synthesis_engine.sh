#!/data/data/com.termux/files/usr/bin/bash
# Phoenix Synthesis Engine – capability assimilation routine

LOG="$HOME/PCS/logs/phoenix_synthesis.log"
AI_ROOT="$HOME/PCS/brain/AI"
echo "=== PHOENIX SYNTHESIS $(date) ===" | tee -a "$LOG"

declare -A AIs=(
  [Whisper]="$AI_ROOT/whisper"
  [Vosk]="$AI_ROOT/vosk"
  [Mistral]="$AI_ROOT/mistral"
  [Ollama]="$AI_ROOT/ollama"
)

for ai in "${!AIs[@]}"; do
  if [ -d "${AIs[$ai]}" ]; then
    echo "[Assimilate] Capturing $ai traits..." | tee -a "$LOG"
    find "${AIs[$ai]}" -type f -name "*.py" -o -name "*.cpp" >> "$LOG"
    echo "[✓] $ai interface recorded."
  else
    echo "[!] $ai directory missing."
  fi
done

echo "[Integrate] Updating Phoenix adapters..." | tee -a "$LOG"
python3 - <<'PYCODE' >> "$LOG" 2>&1
import os, json

ai_paths = {
    "Whisper": os.path.expanduser("~/PCS/brain/AI/whisper"),
    "Vosk": os.path.expanduser("~/PCS/brain/AI/vosk"),
    "Mistral": os.path.expanduser("~/PCS/brain/AI/mistral"),
    "Ollama": os.path.expanduser("~/PCS/brain/AI/ollama"),
}

index = {name: {"path": path, "status": "linked"} for name, path in ai_paths.items()}
with open(os.path.expanduser("~/PCS/brain/AI/Phoenix/synthesis/adapter_index.json"), "w") as f:
    json.dump(index, f, indent=2)

print("Phoenix adapters indexed:", list(index.keys()))
PYCODE

echo "[Finalize] Phoenix synthesis complete ✅" | tee -a "$LOG"

