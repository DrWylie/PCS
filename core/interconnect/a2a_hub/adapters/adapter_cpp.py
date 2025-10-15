#!/data/data/com.termux/files/usr/bin/python3
# Adapter: C++ ↔ Python
# Converts simple print and arithmetic expressions between Python and C++.

import re

def translate_in(code_snippet):
    """Normalize C++ code into intermediate JSON"""
    code = code_snippet.strip()
    normalized = {"type": "cpp_code", "content": code}
    return normalized

def translate_out(normalized):
    """Emit equivalent C++ code from normalized JSON"""
    content = normalized.get("content", "").strip()

    # Handle Python print() -> C++ cout
    if content.startswith("print("):
        inner = content.replace("print(", "").rstrip(")")
        inner = inner.strip("\"'")
        return f'#include <iostream>\nint main() {{ std::cout << {inner} << std::endl; return 0; }}'

    # Handle basic math (Python style)
    if re.match(r"^[0-9+\-*/ ().]+$", content):
        return f'#include <iostream>\nint main() {{ std::cout << ({content}) << std::endl; return 0; }}'

    # Default fallback
    return f"// Unhandled Python -> C++ translation for: {content}"
