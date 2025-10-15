#!/usr/bin/env python3
# A2A Registry with caching, reverse-path flag, and stable import

import os, json, time, importlib.util, hashlib
from datetime import datetime, timezone

BASE = os.path.expanduser("~/PCS/core/interconnect/a2a_hub")
ADAPTER_DIR = os.path.join(BASE, "adapters")
CACHE_DIR = os.path.join(BASE, "registry")
CACHE_FILE = os.path.join(CACHE_DIR, "registry_cache.json")

def _dir_fingerprint(path: str) -> str:
    parts = []
    for root, _, files in os.walk(path):
        for f in files:
            if f.startswith("adapter_") and f.endswith(".py"):
                p = os.path.join(root, f)
                st = os.stat(p)
                parts.append(f"{f}:{int(st.st_mtime)}:{st.st_size}")
    h = hashlib.sha256("|".join(sorted(parts)).encode()).hexdigest()
    return h

def _discover_adapters():
    index = {}
    names = []
    for f in os.listdir(ADAPTER_DIR):
        if not (f.startswith("adapter_") and f.endswith(".py")):
            continue
        body = f[len("adapter_"):-3]      # "<src>-<dst>"
        if "-" not in body: 
            continue
        src, dst = body.split("-", 1)
        names.append((src, dst, f))
    # build reverse availability map
    name_set = set(f for _, _, f in names)
    for src, dst, fname in names:
        reverse = f"adapter_{dst}-{src}.py"
        index[f"{src}->{dst}"] = {
            "module_file": fname,
            "source": src,
            "target": dst,
            "reverse_available": reverse in name_set,
        }
    return index

def _load_cache():
    if not os.path.exists(CACHE_FILE):
        return None
    try:
        with open(CACHE_FILE, "r") as f:
            return json.load(f)
    except Exception:
        return None

def _save_cache(fp: str, index: dict):
    payload = {
        "fingerprint": fp,
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "index": index,
    }
    tmp = CACHE_FILE + ".tmp"
    with open(tmp, "w") as f:
        json.dump(payload, f, indent=2)
    os.replace(tmp, CACHE_FILE)

def get_registry():
    fp = _dir_fingerprint(ADAPTER_DIR)
    cached = _load_cache()
    if cached and cached.get("fingerprint") == fp:
        return cached
    index = _discover_adapters()
    _save_cache(fp, index)
    return {"fingerprint": fp, "generated_at_utc": datetime.now(timezone.utc).isoformat(), "index": index}

def main():
    # optional payload passthrough to prove import path still works
    raw = input() if not os.isatty(0) else "{}"
    try:
        payload = json.loads(raw or "{}")
    except Exception:
        payload = {}
    reg = get_registry()
    print(json.dumps({"status":"ok","registry":reg}, indent=2))

if __name__ == "__main__":
    print = lambda *a, **k: __import__("builtins").print(*a, **k)  # keep print usable
    os.makedirs(CACHE_DIR, exist_ok=True)
    os.makedirs(ADAPTER_DIR, exist_ok=True)
    main()
