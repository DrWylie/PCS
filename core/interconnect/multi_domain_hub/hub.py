#!/data/data/com.termux/files/usr/bin/python3
# PCS Polymath Hub – Dynamic Bridge Registry Version

import os, sys, json
from datetime import datetime, timezone

LOG_DIR = os.path.expanduser("~/PCS/core/interconnect/a2a_hub/logs")
DOMAIN_DIR = os.path.expanduser("~/PCS/core/interconnect/a2a_hub/adapters")
REGISTRY_FILE = os.path.expanduser("~/PCS/core/interconnect/a2a_hub/registry/adapters_index.json")
os.makedirs(LOG_DIR, exist_ok=True)

def log_event(entry):
    with open(f"{LOG_DIR}/hub.log", "a") as f:
        f.write(json.dumps(entry) + "\n")

def load_registry():
    """Load bridge registry from the last sync."""
    if os.path.exists(REGISTRY_FILE):
        try:
            with open(REGISTRY_FILE, "r") as f:
                return json.load(f).get("bridges", {})
        except Exception as e:
            log_event({"status": "error", "detail": f"registry load failed: {str(e)}"})
    return {}

def route_message(payload: dict):
    try:
        src = payload["source_lang"].lower()
        dst = payload["target_lang"].lower()
        message = payload["message"]

        registry = load_registry()
        key = f"{src}->{dst}"
        sys.path.insert(0, DOMAIN_DIR)

        if key in registry:
            bridge_file = registry[key]["file"].replace(".py", "")
            in_mod = __import__(bridge_file)
        else:
            # Fallback when no bridge module is found
            def dummy_bridge(x): 
                return x
            class Dummy:
                context_in = staticmethod(dummy_bridge)
                context_out = staticmethod(dummy_bridge)
            in_mod = Dummy()

        norm = in_mod.context_in(message)
        if hasattr(in_mod, "context_out"):
            translated = in_mod.context_out(norm)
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
