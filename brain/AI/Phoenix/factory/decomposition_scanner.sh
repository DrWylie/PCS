#!/data/data/com.termux/files/usr/bin/bash
# Phoenix Decomposition Scanner — extracts structural "genes" from AIs

AI_ROOT="$HOME/PCS/brain/AI"
OUT="$HOME/PCS/brain/AI/Phoenix/factory/decomposition_index.json"
LOG="$HOME/PCS/logs/decomposition_scanner.log"

echo "=== PHOENIX DECOMPOSITION $(date) ===" | tee -a "$LOG"

declare -A AIs=(
  [Whisper]="$AI_ROOT/whisper"
  [Vosk]="$AI_ROOT/vosk"
  [Mistral]="$AI_ROOT/mistral"
  [Ollama]="$AI_ROOT/ollama"
  [Phoenix]="$AI_ROOT/Phoenix"
)

python3 - <<'PYCODE' > "$OUT" 2>>"$LOG"
import os, json, re

AI_ROOT = os.path.expanduser("~/PCS/brain/AI")
AIs = {
    "Whisper": f"{AI_ROOT}/whisper",
    "Vosk": f"{AI_ROOT}/vosk",
    "Mistral": f"{AI_ROOT}/mistral",
    "Ollama": f"{AI_ROOT}/ollama",
    "Phoenix": f"{AI_ROOT}/Phoenix",
}

index = {}

def scan_functions(path, exts):
    funcs = []
    for root, _, files in os.walk(path):
        for f in files:
            if any(f.endswith(ext) for ext in exts):
                try:
                    with open(os.path.join(root, f), 'r', errors='ignore') as fh:
                        text = fh.read()
                    funcs += re.findall(r'def\s+([a-zA-Z_]\w*)', text)
                    funcs += re.findall(r'void\s+([a-zA-Z_]\w*)', text)
                except Exception:
                    pass
    return list(set(funcs))

for ai, path in AIs.items():
    if not os.path.isdir(path): continue
    data = {
        "path": path,
        "file_count": sum(len(files) for _, _, files in os.walk(path)),
        "languages": list({os.path.splitext(f)[1] for _, _, files in os.walk(path) for f in files if '.' in f}),
        "functions": scan_functions(path, ['.py', '.cpp', '.c', '.h'])
    }
    index[ai] = data

with open(os.path.expanduser("~/PCS/brain/AI/Phoenix/factory/decomposition_index.json"), "w") as f:
    json.dump(index, f, indent=2)

print(json.dumps(index, indent=2))
PYCODE

echo "[✓] Decomposition scan complete. Results saved to $OUT" | tee -a "$LOG"
