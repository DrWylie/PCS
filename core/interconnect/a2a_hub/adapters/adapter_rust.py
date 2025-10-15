#!/data/data/com.termux/files/usr/bin/python3
# PCS A2A Adapter — Rust (Final)

def translate_in(message):
    if isinstance(message, dict):
        message = message.get("message", "")
    if not isinstance(message, str):
        message = str(message)
    return message.replace("println!", "print").replace(";", "").strip()

def translate_out(message):
    if isinstance(message, dict):
        message = message.get("message", "")
    if not isinstance(message, str):
        message = str(message)

    # Extract numeric or text between parentheses
    content = ""
    if "(" in message and ")" in message:
        content = message.split("(", 1)[1].split(")", 1)[0].strip()
    else:
        content = message.strip()

    return f'fn main() {{ println!("{{}}", {content}); }}'
