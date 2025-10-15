#!/data/data/com.termux/files/usr/bin/python3
# Adapter: Python ↔ C++
# Handles bidirectional translation between Python and C++.

import json, re

def translate_in(code_snippet):
    """Normalize Python code into intermediate JSON"""
    normalized = {"type": "python_code", "content": code_snippet.strip()}
    return normalized

def translate_out(normalized):
    """Emit equivalent Python or C++ code depending on content"""
    content = normalized.get("content", "").strip()

    # --- Python → C++ ---
    if content.startswith("print("):
        inner = content.replace("print(", "").rstrip(")")
        inner = inner.strip("\"'")
        return f'#include <iostream>\nint main() {{ std::cout << {inner} << std::endl; return 0; }}'

    # --- C++ → Python ---
    if "#include" in content and "cout" in content:
        # Extract what is being printed
        match = re.search(r"cout\s*<<\s*(.*?)\s*<<", content)
        if match:
            expr = match.group(1).strip()
            return f'print({expr})'
        else:
            return 'print("# Unable to parse C++ cout expression")'

    # --- Default fallback ---
    return f"# Unhandled translation for: {content}"
