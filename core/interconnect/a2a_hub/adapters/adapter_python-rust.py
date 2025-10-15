#!/data/data/com.termux/files/usr/bin/python3
# Adapter: Python ↔ Rust
# Basic conversion between print/variable statements in Python and Rust.

import re, json

def translate_in(code_snippet: str) -> str:
    """Normalize input code for translation"""
    return code_snippet.strip()

def translate_out(normalized: str) -> str:
    code = normalized.strip()

    # --- Python → Rust ---
    if code.startswith("print("):
        inner = re.sub(r"^print\((.*)\)$", r"\1", code)
        return f'fn main() {{ println!("{{}}", {inner}); }}'

    # --- Rust → Python ---
    if "println!" in code:
        inner = re.search(r'println!\(".*?",\s*(.*?)\);', code)
        if inner:
            expr = inner.group(1).strip()
            return f'print({expr})'
        return "# Unable to parse println! expression"

    return f"# Unhandled translation for: {code}"

if __name__ == "__main__":
    import sys, datetime
    try:
        payload = json.loads(sys.stdin.read())
        src = payload.get("source_lang")
        tgt = payload.get("target_lang")
        msg = payload.get("message")
        result = translate_out(translate_in(msg))
        print(json.dumps({
            "status": "ok",
            "source": src,
            "target": tgt,
            "timestamp": datetime.datetime.now(datetime.timezone.utc).isoformat(),
            "translated": result
        }, indent=2))
    except Exception as e:
        print(json.dumps({"status": "error", "detail": str(e)}))
