#!/data/data/com.termux/files/usr/bin/python3
# Adapter: Swift ↔ C++
# Converts Swift print functions and main structures to C++ equivalents and back.

import re, json, datetime

def translate_in(code: str) -> str:
    return code.strip()

def translate_out(code: str) -> str:
    # --- Swift → C++ ---
    if "print(" in code and "func main" in code:
        match = re.search(r'print\((.*?)\)', code)
        if match:
            expr = match.group(1).strip()
            return f'#include <iostream>\nint main() {{ std::cout << {expr} << std::endl; return 0; }}'
        return "// Unable to parse Swift print expression"

    # --- C++ → Swift ---
    if "#include" in code and "std::cout" in code:
        match = re.search(r'std::cout\s*<<\s*(.*?)\s*<<', code)
        if match:
            expr = match.group(1).strip()
            return f'import Foundation\nfunc main() {{ print({expr}) }}\nmain()'
        return "// Unable to parse C++ cout expression"

    # --- Default fallback ---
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
