#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS Triage Repair Pass
# Attempts auto-fix of common PCS script syntax issues

set -e
BIN="$HOME/PCS/bin"
LOG="$HOME/PCS/triage_repair.log"
echo "=== PCS Triage Repair Pass ===" | tee "$LOG"
date | tee -a "$LOG"

for f in "$BIN"/*.sh; do
    echo "" | tee -a "$LOG"
    echo "[*] Checking $f" | tee -a "$LOG"

    # First syntax check
    if bash -n "$f" 2>/dev/null; then
        echo "   ✓ Syntax OK" | tee -a "$LOG"
        continue
    fi

    echo "   ✗ Broken, attempting repair..." | tee -a "$LOG"
    cp "$f" "$f.bak"

    # 1. Comment out stray headers like "=== blah ==="
    sed -i 's/^\([=]\{3,\}.*[=]\{3,\}\)/# \1/' "$f"

    # 2. Fix unterminated quotes (simple heuristic: add missing ')
    UNBALANCED=$(grep -o "'" "$f" | wc -l)
    if [ $((UNBALANCED % 2)) -ne 0 ]; then
        echo "     -> Adding closing quote" | tee -a "$LOG"
        echo "'" >> "$f"
    fi

    # 3. Fix unterminated double quotes
    UNBALANCED=$(grep -o '"' "$f" | wc -l)
    if [ $((UNBALANCED % 2)) -ne 0 ]; then
        echo "     -> Adding closing double quote" | tee -a "$LOG"
        echo '"' >> "$f"
    fi

    # 4. Fix unterminated if/for/while blocks
    OPEN_IF=$(grep -c "if " "$f")
    CLOSE_IF=$(grep -c "^fi" "$f")
    if [ $OPEN_IF -gt $CLOSE_IF ]; then
        echo "     -> Adding missing 'fi'" | tee -a "$LOG"
        echo "fi" >> "$f"
    fi

    OPEN_FOR=$(grep -c "for " "$f")
    CLOSE_FOR=$(grep -c "^done" "$f")
    if [ $OPEN_FOR -gt $CLOSE_FOR ]; then
        echo "     -> Adding missing 'done'" | tee -a "$LOG"
        echo "done" >> "$f"
    fi

    OPEN_WHILE=$(grep -c "while " "$f")
    if [ $OPEN_WHILE -gt $CLOSE_FOR ]; then
        echo "     -> Adding missing 'done' for while" | tee -a "$LOG"
        echo "done" >> "$f"
    fi

    # Validate again
    if bash -n "$f" 2>/dev/null; then
        echo "   ✓ Repair successful" | tee -a "$LOG"
    else
        echo "   ✗ Still broken (check manually)" | tee -a "$LOG"
    fi
done

echo "" | tee -a "$LOG"
echo "=== Repair pass complete ===" | tee -a "$LOG"

# === BEGIN BODY ===

# === END BODY ===
