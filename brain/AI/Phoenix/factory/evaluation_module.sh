#!/data/data/com.termux/files/usr/bin/bash
# Phoenix Evaluation Module — ranks AI components for synthesis

INDEX="$HOME/PCS/brain/AI/Phoenix/factory/decomposition_index.json"
OUT="$HOME/PCS/brain/AI/Phoenix/factory/evaluation_index.json"
LOG="$HOME/PCS/logs/evaluation_module.log"

echo "=== PHOENIX EVALUATION $(date) ===" | tee -a "$LOG"

python3 - <<'PYCODE' > "$OUT" 2>>"$LOG"
import json, os, math

index_path = os.path.expanduser("~/PCS/brain/AI/Phoenix/factory/decomposition_index.json")
out_path = os.path.expanduser("~/PCS/brain/AI/Phoenix/factory/evaluation_index.json")

if not os.path.exists(index_path):
    print("Decomposition index missing.")
    exit(1)

with open(index_path) as f:
    data = json.load(f)

def score(entry):
    fc = entry.get("file_count", 1)
    fl = len(entry.get("functions", []))
    lang_div = len(entry.get("languages", []))
    return round(math.log1p(fc + fl) * (1 + 0.2 * lang_div), 3)

ranked = {}
for name, entry in data.items():
    ranked[name] = {
        "file_count": entry.get("file_count", 0),
        "function_count": len(entry.get("functions", [])),
        "languages": entry.get("languages", []),
        "score": score(entry)
    }

max_score = max([v["score"] for v in ranked.values()]) if ranked else 1
for v in ranked.values():
    v["normalized"] = round(v["score"] / max_score, 3)

with open(out_path, "w") as f:
    json.dump(ranked, f, indent=2)

print(json.dumps(ranked, indent=2))
PYCODE

echo "[✓] Evaluation complete. Results saved to $OUT" | tee -a "$LOG"
