#!/data/data/com.termux/files/usr/bin/python3
# Adapter: JavaScript ↔ TypeScript
# Performs direct syntax pass-through with type inference stubs.

import re, json, datetime

def translate_in(code: str) -> str:
    return code.strip()

def translate_out(code: str) -> str:
    # --- JS → TS ---
    if "console.log" in code:
        # Example: console.log(42);
        return f"function main(): void {{ {code.strip()} }}"  # adds TypeScript signature

    # --- TS → JS ---
    if "function" in code and ": void" in code:
        # Remove type annotations
        out = re.sub(r":\s*void", "", code)
        return re.sub(r"function\s+(\w+)\s*\(\)\s*", r"\1 = function() ", out)

    return f"// Unhandled translation for: {code}"

if __name__ == "__main__":
    try:
        payload = json.loads(input())
        src, tgt, msg = payload["source_lang"], payload["target_lang"], payload["message"]
        translated = translate_out(translate_in(msg))
        print(json.dumps({
            "status": "ok",
            "source": src,
            "target": tgt,
            "timestamp": datetime.datetime.now(datetime.timezone.utc).isoformat(),
            "translated": translated
        }, indent=2))
    except Exception as e:
        print(json.dumps({"status": "error", "detail": str(e)}))
