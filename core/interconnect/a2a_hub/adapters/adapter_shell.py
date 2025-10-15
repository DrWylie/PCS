#!/data/data/com.termux/files/usr/bin/python3
# Adapter: Shell ↔ Python (Enhanced)
# Handles bidirectional translation between simple shell and Python commands.

import json, re

def translate_in(command):
    """Normalize shell command into intermediate JSON"""
    normalized = {"type": "shell_command", "content": command.strip()}
    return normalized

def translate_out(normalized):
    """Emit equivalent Python code"""
    content = normalized.get("content", "").strip()

    # echo → print
    if content.startswith("echo "):
        text = content[5:].strip()
        return f'print("{text}")'

    # variable assignment (VAR=value)
    if re.match(r"^[A-Za-z_][A-Za-z0-9_]*=", content):
        return f'{content.replace("=", " = ")}'

    # simple arithmetic: expr $((1+2))
    if "$((" in content and "))" in content:
        expr = content.split("$((")[1].split("))")[0]
        return f"print({expr})"

    # default fallthrough
    return f"# Unhandled Shell -> Python translation for: {content}"
