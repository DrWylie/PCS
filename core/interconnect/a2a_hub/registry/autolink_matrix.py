#!/data/data/com.termux/files/usr/bin/python3
# PCS A2A Hub — AutoLink Matrix Generator
# Expands all adapter interconnections automatically

import os, json, re
from datetime import datetime, timezone

ADAPTER_DIR = os.path.expanduser("~/PCS/core/interconnect/a2a_hub/adapters")
REGISTRY_PATH = os.path.expanduser("~/PCS/core/interconnect/a2a_hub/registry/adapters_index.json")

def discover_languages():
    langs = set()
    for f in os.listdir(ADAPTER_DIR):
        if f.startswith("adapter_") and f.endswith(".py"):
            name = f.replace("adapter_", "").replace(".py", "")
            parts = re.split(r"[-_]", name)
            if len(parts) == 2:
                langs.update(parts)
            elif len(parts) == 1:
                langs.add(parts[0])
    return sorted(langs)

def load_registry():
    if os.path.exists(REGISTRY_PATH):
        with open(REGISTRY_PATH, "r") as f:
            return json.load(f)
    return {"timestamp": "", "adapters": {}}

def save_registry(reg):
    reg["timestamp"] = datetime.now(timezone.utc).isoformat()
    with open(REGISTRY_PATH, "w") as f:
        json.dump(reg, f, indent=2)

def ensure_adapter_stub(src, dst):
    """Creates empty adapter stub if missing."""
    fname = f"adapter_{src}-{dst}.py"
    fpath = os.path.join(ADAPTER_DIR, fname)
    if not os.path.exists(fpath):
        with open(fpath, "w") as f:
            f.write(f"#!/data/data/com.termux/files/usr/bin/python3\n")
            f.write(f"# Auto-generated adapter: {src} → {dst}\n\n")
            f.write(f"def translate_in(code):\n    return code  # placeholder\n\n")
            f.write(f"def translate_out(code):\n    return code  # placeholder\n")
        os.chmod(fpath, 0o755)
        print(f"[+] Created {fname}")

def generate_matrix():
    registry = load_registry()
    adapters = registry.get("adapters", {})
    langs = discover_languages()
    total_pairs = 0

    for src in langs:
        for dst in langs:
            if src == dst:
                continue
            key = f"{src}->{dst}"
            if key not in adapters:
                fname = f"adapter_{src}-{dst}.py"
                path = os.path.join(ADAPTER_DIR, fname)
                adapters[key] = {
                    "file": fname,
                    "source": src,
                    "target": dst,
                    "path": path
                }
                ensure_adapter_stub(src, dst)
                total_pairs += 1

    registry["adapters"] = adapters
    save_registry(registry)
    print(f"Matrix expanded. Total {len(langs)} languages, {total_pairs} new links generated.")

if __name__ == "__main__":
    generate_matrix()
