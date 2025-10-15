#!/usr/bin/env python3
# Bridge heartbeat: import bridges and sanity-check context_* exists

from datetime import datetime, timezone

BASE = os.path.expanduser("~/PCS/core/interconnect/a2a_hub")
DOMAIN_DIR = os.path.join(BASE, "bridges")
LOG_DIR = os.path.join(BASE, "logs")

def load_mod(path):
    name = os.path.splitext(os.path.basename(path))[0]
    spec.loader.exec_module(mod)  # type: ignore
    return mod

def main():
    os.makedirs(LOG_DIR, exist_ok=True)
    results = []
    for f in sorted(os.listdir(DOMAIN_DIR)):
        if not (f.startswith("bridge_") and f.endswith(".py")):
            continue
        p = os.path.join(DOMAIN_DIR, f)
        status = {"file": f, "ok": False, "detail": ""}
        try:
            m = load_mod(p)
            has_in  = callable(getattr(m, "context_in",  None))
            has_out = callable(getattr(m, "context_out", None))
            status["ok"] = bool(has_in and has_out)
            if not status["ok"]:
                status["detail"] = "missing context_in/context_out"
        except Exception as e:
            status["detail"] = f"import_error: {e}"
        results.append(status)
    report = {
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "summary": {
            "total": len(results),
            "healthy": sum(1 for r in results if r["ok"]),
            "broken":  sum(1 for r in results if not r["ok"]),
        },
        "results": results,
    }
    out = os.path.join(LOG_DIR, f"heartbeat_{datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%SZ')}.json")
    with open(out, "w") as f:
        json.dump(report, f, indent=2)
    print(json.dumps(report["summary"], indent=2))
    print(out)

if __name__ == "__main__":
    main()
