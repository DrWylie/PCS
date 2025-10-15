#!/data/data/com.termux/files/usr/bin/bash
# PCS — Universal Auto-Normalizer
# Normalizes runnable scripts of all types for Termux

set -euo pipefail

FILE="${1:-}"
[ -n "$FILE" ] || { echo "[ERR] no file given"; exit 1; }
[ -f "$FILE" ] || { echo "[ERR] not found: $FILE"; exit 1; }

timestamp(){ date +"%Y%m%d-%H%M%S"; }
BAK="${FILE}.bak-$(timestamp)"
cp -a "$FILE" "$BAK"
echo "[PCS] backup: $BAK"

# Sanitize
sed -i 's/\xC2\xA0/ /g; s/\r$//g' "$FILE" 2>/dev/null || true

# Detect extension
ext="${FILE##*.}"
case "$ext" in
  sh)
    SHEBANG="/data/data/com.termux/files/usr/bin/bash"
    PRE="set -euo pipefail"
    ;;
  py)
    SHEBANG="/data/data/com.termux/files/usr/bin/python"
    PRE=""
    ;;
  pl)
    SHEBANG="/data/data/com.termux/files/usr/bin/perl"
    PRE=""
    ;;
  rb)
    SHEBANG="/data/data/com.termux/files/usr/bin/ruby"
    PRE=""
    ;;
  js)
    SHEBANG="/data/data/com.termux/files/usr/bin/node"
    PRE=""
    ;;
  go)
    SHEBANG="/data/data/com.termux/files/usr/bin/env go run"
    PRE=""
    ;;
  *)
    echo "[PCS] Non-runnable file, sanitized only."
    exit 0
    ;;
esac

# Ensure shebang
if ! head -n1 "$FILE" | grep -q '^#!'; then
  printf '#!%s\n' "$SHEBANG" | cat - "$FILE" > "$FILE.tmp" && mv "$FILE.tmp" "$FILE"
else
  sed -i "1s|^#!.*$|#!${SHEBANG}|" "$FILE"
fi

# Insert preamble if defined
if [ -n "$PRE" ] && ! grep -qF "$PRE" "$FILE"; then
  awk -v P="$PRE" 'NR==1{print;print P;next}1' "$FILE" > "$FILE.tmp" && mv "$FILE.tmp" "$FILE"
fi

# Add markers for code bodies
grep -q "=== BEGIN BODY ===" "$FILE" || printf '\n# === BEGIN BODY ===\n' >> "$FILE"
grep -q "=== END BODY ===" "$FILE"   || printf '\n# === END BODY ===\n'   >> "$FILE"

chmod +x "$FILE"
echo "[PCS] normalized: $FILE"
