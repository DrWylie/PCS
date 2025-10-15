#!/data/data/com.termux/files/usr/bin/python3
# PCS Polymath Hub — Bridge Registry Sync

import os, json, re
from datetime import datetime, timezone

DOMAIN_DIR = os.path.expanduser("~/PCS/core/interconnect/a2a_hub/bridges")
REGISTRY_PATH = os.path.expanduser("~/PCS/core/interconnect/a2a_hub/registry/bridges_index.json")

def discover_bridges():
    bridges = {}
    if not os.path.exists(DOMAIN_DIR):
        return bridges

    for f in os.listdir(DOMAIN_DIR):
        if f.startswith("bridge_") and f.endswith(".py"):
            name = f.replace("bridge_", "").replace(".py", "")
            parts = re.split(r"[-_]", name)
            if len(parts) == 2:
                src, dst = parts
            else:
                src, dst = parts[0], "unknown"
            bridges[f"{src}->{dst}"] = {
                "file": f,
                "source": src,
                "target": dst,
                "path": os.path.join(DOMAIN_DIR, f)
            }
    return bridges

def sync_registry():
    registry = {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "bridges": discover_bridges()
    }
    with open(REGISTRY_PATH, "w") as f:
        json.dump(registry, f, indent=2)
    return registry

if __name__ == "__main__":
    data = sync_registry()
    print(json.dumps(data, indent=2))
