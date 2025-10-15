#!/data/data/com.termux/files/usr/bin/bash
# Phoenix Adaptation Engine — applies synthesis manifest to core AI

MANIFEST="$HOME/PCS/brain/AI/Phoenix/factory/synthesis_manifest.json"
CORE="$HOME/PCS/brain/AI/Phoenix/core"
LOG="$HOME/PCS/logs/adaptation_engine.log"

echo "=== PHOENIX ADAPTATION ENGINE $(date) ===" | tee -a "$LOG"

python3 - <<'PYCODE' 2>>"$LOG"
import json, os, shutil, datetime

manifest_path = os.path.expanduser("~/PCS/brain/AI/Phoenix/factory/synthesis_manifest.json")
core_path = os.path.expanduser("~/PCS/brain/AI/Phoenix/core")
adapt_log = os.path.expanduser("~/PCS/logs/adaptation_summary.json")

if not os.path.exists(manifest_path):
    print("Synthesis manifest missing.")
    exit(1)

os.makedirs(core_path, exist_ok=True)

with open(manifest_path) as f:
    manifest = json.load(f)

summary = {
    "timestamp": datetime.datetime.now().isoformat(),
    "sources_applied": [],
    "core_updates": []
}

for trait in manifest.get("merged_traits", []):
    src = trait["source"]
    weight = trait["trait_weight"]
    summary["sources_applied"].append(src)

    # simulate integration
    update_dir = os.path.join(core_path, f"module_{src.lower()}")
    os.makedirs(update_dir, exist_ok=True)
    info_path = os.path.join(update_dir, "integration_note.txt")
    with open(info_path, "w") as f:
        f.write(f"Integrated trait from {src}\nWeight: {weight}\n")

    summary["core_updates"].append({
        "module": update_dir,
        "source": src,
        "weight": weight
    })

with open(adapt_log, "w") as f:
    json.dump(summary, f, indent=2)

print(json.dumps(summary, indent=2))
PYCODE

echo "[✓] Adaptation cycle complete. Phoenix core updated." | tee -a "$LOG"
