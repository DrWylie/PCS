#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS Auto-Heal Pass - one-time repair sweep

LOG=~/PCS/logs/autoheal_pass.log
REG=~/PCS/state/autoheal_registry.json

echo "=== PCS Auto-Heal Pass ===" | tee -a "$LOG"
date | tee -a "$LOG"

# Ensure registry exists
[ -f "$REG" ] || echo "{}" > "$REG"

# List of known PCS scripts to check
SCRIPTS=$(find ~/PCS -type f -name "*.sh")

for f in $SCRIPTS; do
    echo "[*] Checking $f ..." | tee -a "$LOG"

    if bash -n "$f" 2>/dev/null; then
        echo "   ✓ $f syntax OK" | tee -a "$LOG"
        jq --arg f "$f" '.[$f] = "OK"' "$REG" > "$REG.tmp" && mv "$REG.tmp" "$REG"
    else
        echo "   ✗ $f has errors, attempting repair..." | tee -a "$LOG"

        # Simple repair: remove Windows CRLF, trailing spaces
        sed -i 's/\r$//' "$f"
        sed -i 's/[ \t]*$//' "$f"

        if bash -n "$f" 2>/dev/null; then
            echo "   [✓] $f repaired successfully" | tee -a "$LOG"
            jq --arg f "$f" '.[$f] = "Repaired"' "$REG" > "$REG.tmp" && mv "$REG.tmp" "$REG"
        else
            echo "   [x] $f could not be auto-repaired" | tee -a "$LOG"
            jq --arg f "$f" '.[$f] = "Broken"' "$REG" > "$REG.tmp" && mv "$REG.tmp" "$REG"
        fi
    fi
done

echo "=== Auto-Heal Pass complete ===" | tee -a "$LOG"
# Auto-feed PGI events
if [ $? -eq 0 ]; then
    echo "[CROSS] $(date) - Auto-Heal cycle completed successfully" >> $HOME/PCS/logs/pgi_events.log
else
    echo "[MAJOR] $(date) - Auto-Heal detected repair failure" >> $HOME/PCS/logs/pgi_events.log
fi
# Run PGI Reporter after each Auto-Heal cycle
$HOME/PCS/bin/pcs_pgi_report.sh >> $HOME/PCS/logs/pgi_report_auto.log 2>&1

# === BEGIN BODY ===

# === END BODY ===
