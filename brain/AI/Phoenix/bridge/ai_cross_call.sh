#!/data/data/com.termux/files/usr/bin/bash
# AI Cross-Call Bridge — enable function-level interoperability

LOG="$HOME/PCS/logs/ai_cross_call.log"
INDEX="$HOME/PCS/brain/AI/Phoenix/synthesis/adapter_index.json"
echo "=== AI CROSS-CALL BRIDGE $(date) ===" | tee -a "$LOG"

if [ ! -f "$INDEX" ]; then
  echo "[!] Missing adapter index. Run synthesis first." | tee -a "$LOG"
  exit 1
fi

call_ai() {
  local ai="$1"
  local task="$2"
  local path
  path=$(jq -r --arg a "$ai" '.[$a].path' "$INDEX")

  if [ "$path" == "null" ] || [ ! -d "$path" ]; then
    echo "[X] $ai not found." | tee -a "$LOG"
    return 1
  fi

  echo "[Invoke] $ai -> Task: $task" | tee -a "$LOG"
  case "$ai" in
    "Whisper")  python3 "$path"/run_whisper.py "$task" 2>>"$LOG" ;;
    "Vosk")     python3 "$path"/run_vosk.py "$task" 2>>"$LOG" ;;
    "Mistral")  "$path"/mistral_exec.sh "$task" 2>>"$LOG" ;;
    "Ollama")   "$path"/ollama_run.sh "$task" 2>>"$LOG" ;;
    *) echo "[!] Unknown AI: $ai" | tee -a "$LOG" ;;
  esac
}

# Example sequence — test relay through Phoenix I/O
call_ai "Whisper" "audio_transcribe_test.wav"
call_ai "Vosk" "validate_transcription"
call_ai "Mistral" "contextualize_output"
call_ai "Ollama" "generate_response"

echo "[✓] AI Cross-Call Bridge active." | tee -a "$LOG"
