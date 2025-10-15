#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS Auto-Heal Loop - repairs broken scripts continuously and logs registry

LOG=~/PCS/logs/autoheal.log
STATE=~/PCS/state
REGISTRY=$STATE/autoheal_registry.json

mkdir -p "$STATE" ~/PCS/logs

# Initialize registry if missing
if [ ! -f "$REGISTRY" ]; then
    echo "[]" > "$REGISTRY"
fi

echo "=== PCS Auto-Heal Loop Started at $(date) ===" | tee -a "$LOG"

while true; do
    find ~/PCS -type f -name "*.sh" | while read -r f; do
        if ! bash -n "$f" 2>/dev/null; then
            echo "[!] Broken script detected: $f" | tee -a "$LOG"

            # Backup original
            cp "$f" "$f.bak"

            # Attempt fix - strip CR and trailing spaces
            sed -i 's/\r//' "$f"
            sed -i 's/[ \t]*$//' "$f"

            if bash -n "$f" 2>/dev/null; then
                echo "[✓] Fixed: $f" | tee -a "$LOG"
                STATUS="fixed"
            else
                echo "[x] Still broken: $f (backup at $f.bak)" | tee -a "$LOG"
                STATUS="failed"
            fi

            # Append to registry
            TMP=$(mktemp)
            jq --arg file "$f" \
               --arg time "$(date)" \
               --arg status "$STATUS" \
               '. += [{"file":$file,"time":$time,"status":$status}]' \
               "$REGISTRY" > "$TMP" && mv "$TMP" "$REGISTRY"
        fi
    done

    sleep 60
done

# === BEGIN BODY ===

# === END BODY ===
