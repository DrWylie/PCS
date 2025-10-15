#!/data/data/com.termux/files/usr/bin/python3
# PCS Polymath Hub — AutoLink Matrix Generator
# Expands all bridge interconnections automatically

import os, json, re
from datetime import datetime, timezone

DOMAIN_DIR = os.path.expanduser("~/PCS/core/interconnect/a2a_hub/bridges")
REGISTRY_PATH = os.path.expanduser("~/PCS/core/interconnect/a2a_hub/registry/bridges_index.json")

def discover_domains():
    langs = set()
    for f in os.listdir(DOMAIN_DIR):
        if f.startswith("bridge_") and f.endswith(".py"):
            name = f.replace("bridge_", "").replace(".py", "")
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
    return {"timestamp": "", "bridges": {}}

def save_registry(reg):
    reg["timestamp"] = datetime.now(timezone.utc).isoformat()
    with open(REGISTRY_PATH, "w") as f:
        json.dump(reg, f, indent=2)

def ensure_bridge_stub(src, dst):
    """Creates empty bridge stub if missing."""
    fname = f"bridge_{src}-{dst}.py"
    fpath = os.path.join(DOMAIN_DIR, fname)
    if not os.path.exists(fpath):
        with open(fpath, "w") as f:
            f.write(f"#!/data/data/com.termux/files/usr/bin/python3\n")
            f.write(f"# Auto-generated bridge: {src} → {dst}\n\n")
            f.write(f"def context_in(code):\n    return code  # placeholder\n\n")
            f.write(f"def context_out(code):\n    return code  # placeholder\n")
        os.chmod(fpath, 0o755)
        print(f"[+] Created {fname}")

def generate_matrix():
    registry = load_registry()
    bridges = registry.get("bridges", {})
    langs = discover_domains()
    total_pairs = 0

    for src in langs:
        for dst in langs:
            if src == dst:
                continue
            key = f"{src}->{dst}"
            if key not in bridges:
                fname = f"bridge_{src}-{dst}.py"
                path = os.path.join(DOMAIN_DIR, fname)
                bridges[key] = {
                    "file": fname,
                    "source": src,
                    "target": dst,
                    "path": path
                }
                ensure_bridge_stub(src, dst)
                total_pairs += 1

    registry["bridges"] = bridges
    save_registry(registry)
    print(f"Matrix expanded. Total {len(langs)} domains, {total_pairs} new links generated.")

if __name__ == "__main__":
    generate_matrix()
