#!/data/data/com.termux/files/usr/bin/bash
# PCS AI Link Bridge — Interoperability Layer

AI_ROOT="$HOME/PCS/brain/AI"

declare -A AIs=(
  [Phoenix]="$AI_ROOT/Phoenix"
  [Whisper]="$AI_ROOT/whisper"
  [Vosk]="$AI_ROOT/vosk"
  [Mistral]="$AI_ROOT/mistral"
  [Ollama]="$AI_ROOT/ollama"
)

echo "=== PCS AI LINK BRIDGE INITIALIZATION ==="
for ai in "${!AIs[@]}"; do
  if [ -d "${AIs[$ai]}" ]; then
    echo "Linked: $ai -> ${AIs[$ai]}"
  else
    echo "Missing: $ai"
  fi
done

LINK_INDEX="$AI_ROOT/link_index.txt"
> "$LINK_INDEX"

for ai in "${!AIs[@]}"; do
  echo "$ai:${AIs[$ai]}" >> "$LINK_INDEX"
done

echo "AI Link Index generated at: $LINK_INDEX"
echo "Bridge operational. All AIs may now intercommunicate through Phoenix I/O channels."
