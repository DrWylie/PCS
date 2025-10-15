#!/data/data/com.termux/files/usr/bin/bash
# Phoenix Synthesis Integrator — merges top-ranked AI traits

EVAL="$HOME/PCS/brain/AI/Phoenix/factory/evaluation_index.json"
OUT="$HOME/PCS/brain/AI/Phoenix/factory/synthesis_manifest.json"
LOG="$HOME/PCS/logs/synthesis_integrator.log"

echo "=== PHOENIX SYNTHESIS INTEGRATOR $(date) ===" | tee -a "$LOG"

python3 - <<'PYCODE' > "$OUT" 2>>"$LOG"
import json, os, random

eval_path = os.path.expanduser("~/PCS/brain/AI/Phoenix/factory/evaluation_index.json")
out_path = os.path.expanduser("~/PCS/brain/AI/Phoenix/factory/synthesis_manifest.json")

if not os.path.exists(eval_path):
    print("Evaluation index missing.")
    exit(1)

with open(eval_path) as f:
    scores = json.load(f)

# Choose top performing AIs (>= 0.75 normalized)
top = {k: v for k, v in scores.items() if v.get("normalized", 0) >= 0.75}

manifest = {
    "timestamp": os.popen("date").read().strip(),
    "source_count": len(top),
    "merged_traits": [],
    "sources": list(top.keys())
}

for name, entry in top.items():
    traits = {
        "source": name,
        "languages": entry.get("languages", []),
        "function_count": entry.get("function_count", 0),
        "trait_weight": round(entry.get("normalized", 0) + random.uniform(0.01, 0.05), 3)
    }
    manifest["merged_traits"].append(traits)

manifest["Phoenix_synthesis_score"] = round(sum([t["trait_weight"] for t in manifest["merged_traits"]]) / len(manifest["merged_traits"]), 3) if manifest["merged_traits"] else 0.0

with open(out_path, "w") as f:
    json.dump(manifest, f, indent=2)

print(json.dumps(manifest, indent=2))
PYCODE

echo "[✓] Synthesis manifest generated at $OUT" | tee -a "$LOG"
