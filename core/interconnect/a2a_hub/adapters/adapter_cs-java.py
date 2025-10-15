#!/data/data/com.termux/files/usr/bin/python3
# Adapter: C# ↔ Java
# Converts simple output and class definitions between C# and Java.

import re, json, datetime

def translate_in(code: str) -> str:
    return code.strip()

def translate_out(code: str) -> str:
    # --- C# → Java ---
    if "Console.WriteLine" in code:
        match = re.search(r'Console\.WriteLine\((.*?)\)', code)
        if match:
            expr = match.group(1).strip()
            return f'public class Main {{ public static void main(String[] args) {{ System.out.println({expr}); }} }}'
        return "// Unable to parse Console.WriteLine expression"

    # --- Java → C# ---
    if "System.out.println" in code:
        match = re.search(r'System\.out\.println\((.*?)\)', code)
        if match:
            expr = match.group(1).strip()
            return f'using System;\nclass Program {{ static void Main() {{ Console.WriteLine({expr}); }} }}'
        return "// Unable to parse System.out.println expression"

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
