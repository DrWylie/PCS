#!/data/data/com.termux/files/usr/bin/python3
# PCS A2A Hub — Adapter Registry Sync

import os, json, re
from datetime import datetime, timezone

ADAPTER_DIR = os.path.expanduser("~/PCS/core/interconnect/a2a_hub/adapters")
REGISTRY_PATH = os.path.expanduser("~/PCS/core/interconnect/a2a_hub/registry/adapters_index.json")

def discover_adapters():
    adapters = {}
    if not os.path.exists(ADAPTER_DIR):
        return adapters

    for f in os.listdir(ADAPTER_DIR):
        if f.startswith("adapter_") and f.endswith(".py"):
            name = f.replace("adapter_", "").replace(".py", "")
            parts = re.split(r"[-_]", name)
            if len(parts) == 2:
                src, dst = parts
            else:
                src, dst = parts[0], "unknown"
            adapters[f"{src}->{dst}"] = {
                "file": f,
                "source": src,
                "target": dst,
                "path": os.path.join(ADAPTER_DIR, f)
            }
    return adapters

def sync_registry():
    registry = {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "adapters": discover_adapters()
    }
    with open(REGISTRY_PATH, "w") as f:
        json.dump(registry, f, indent=2)
    return registry

if __name__ == "__main__":
    data = sync_registry()
    print(json.dumps(data, indent=2))
