def translate_in(message: str) -> str:
    # Convert incoming JS code to normalized intermediate
    return message.strip()

def translate_out(norm: str) -> str:
    # Actual JS → Python conversion
    if "console.log(" in norm:
        inner = norm.split("console.log(")[1].split(")")[0]
        return f"print({inner})"
    return f"# Unhandled JS → Python translation for: {norm}"
