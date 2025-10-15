#!/data/data/com.termux/files/usr/bin/python3
# PCS A2A Hub — Dynamic Adapter Registry Version

import sys, json, os, importlib
from datetime import datetime, timezone

LOG_DIR = os.path.expanduser("~/PCS/core/interconnect/a2a_hub/logs")
ADAPTER_DIR = os.path.expanduser("~/PCS/core/interconnect/a2a_hub/adapters")
REGISTRY_FILE = os.path.expanduser("~/PCS/core/interconnect/a2a_hub/registry/adapters_index.json")
os.makedirs(LOG_DIR, exist_ok=True)

def log_event(entry):
    with open(f"{LOG_DIR}/hub.log", "a") as f:
        f.write(json.dumps(entry) + "\n")

def load_registry():
    """Load adapter registry from the last sync."""
    if os.path.exists(REGISTRY_FILE):
        try:
            with open(REGISTRY_FILE, "r") as f:
                return json.load(f).get("adapters", {})
        except Exception as e:
            log_event({"status": "error", "detail": f"registry_load_failed: {str(e)}"})
    return {}

def route_message(payload: dict):
    try:
        src = payload["source_lang"].lower()
        dst = payload["target_lang"].lower()
        message = payload["message"]

        registry = load_registry()
        key = f"{src}->{dst}"
        sys.path.insert(0, ADAPTER_DIR)

        if key in registry:
            adapter_file = registry[key]["file"].replace(".py", "")
            in_mod = importlib.import_module(adapter_file)
        else:
            in_mod = importlib.import_module(f"adapter_{src}")

        importlib.reload(in_mod)

        norm = in_mod.translate_in(message)
        if hasattr(in_mod, "translate_out"):
            translated = in_mod.translate_out(norm)
        else:
            translated = norm

        result = {
            "status": "ok",
            "source": src,
            "target": dst,
            "reverse_available": False,
            "timestamp": datetime.now(timezone.utc).isoformat(),
            "translated": translated
        }

        log_event(result)
        return result

    except Exception as e:
        err = {"status": "error", "detail": str(e)}
        log_event(err)
        return err

if __name__ == "__main__":
    raw = sys.stdin.read()
    try:
        data = json.loads(raw) if isinstance(raw, str) else {}
    except:
        data = {}
    print(json.dumps(route_message(data), indent=2))
