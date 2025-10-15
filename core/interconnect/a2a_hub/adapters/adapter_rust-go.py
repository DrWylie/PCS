#!/data/data/com.termux/files/usr/bin/python3
# Adapter: Rust ↔ Go
# Translates simple print/variable expressions between Rust and Go.

import re, json, datetime

def translate_in(code: str) -> str:
    return code.strip()

def translate_out(code: str) -> str:
    # --- Rust → Go ---
    if "println!" in code:
        match = re.search(r'println!\(".*?",\s*(.*?)\);', code)
        if match:
            expr = match.group(1).strip()
            return f'package main\nimport "fmt"\nfunc main() {{ fmt.Println({expr}) }}'
        return "// Unable to parse println! expression"

    # --- Go → Rust ---
    if "fmt.Println" in code:
        match = re.search(r'fmt\.Println\((.*?)\)', code)
        if match:
            expr = match.group(1).strip()
            return f'fn main() {{ println!("{{}}", {expr}); }}'
        return "// Unable to parse fmt.Println expression"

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
