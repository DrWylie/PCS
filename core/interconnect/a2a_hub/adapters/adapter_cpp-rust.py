#!/data/data/com.termux/files/usr/bin/python3
# Adapter: C++ ↔ Rust
# Converts basic I/O and structure syntax.

import re

def translate_in(code_snippet: str) -> str:
    """Normalize input code"""
    return code_snippet.strip()

def translate_out(normalized: str) -> str:
    content = normalized.strip()

    # --- C++ → Rust ---
    if "#include" in content and "cout" in content:
        match = re.search(r'cout\s*<<\s*(.*?);', content)
        if match:
            expr = match.group(1).strip()
            return f'fn main() {{ println!("{{}}", {expr}); }}'
        return "// Unable to parse cout expression"

    # --- Rust → C++ ---
    if "println!" in content:
        match = re.search(r'println!\(".*?",\s*(.*?)\);', content)
        if match:
            expr = match.group(1).strip()
            return f'#include <iostream>\nint main() {{ std::cout << {expr} << std::endl; }}'
        return "// Unable to parse println! expression"

    return f"// Unhandled translation for: {content}"
