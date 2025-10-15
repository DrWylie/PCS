#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS Hyperindex Listener

STATE="$HOME/PCS/state"
LOGS="$HOME/PCS/logs"

mkdir -p "$STATE" "$LOGS"

start_hyperindex_listener() {
    if pgrep -f "pcs_hyperindex_listener" >/dev/null; then
        echo "[*] Hyperindex Listener already running."
    else
        (
            exec -a pcs_hyperindex_listener bash -c '
                tail -F "$HOME/PCS/inbox/hyperindex.commands" 2>/dev/null | while read -r line; do
                    [[ -z "$line" ]] && continue
                    echo "[✓] Received Hyperindex command: $line" >> "$HOME/PCS/logs/hyperindex.log"
                    case "$line" in
                        status) echo "PCS: Core systems operational." >> "$HOME/PCS/logs/hyperindex.log" ;;
                        logs)   tail -n 20 "$HOME/PCS/logs/"*.log 2>/dev/null >> "$HOME/PCS/logs/hyperindex.log" ;;
                        ping)   echo "PCS: Hyperindex pong at $(date)" >> "$HOME/PCS/logs/hyperindex.log" ;;
                        *)      echo "PCS: Unknown command '$line'" >> "$HOME/PCS/logs/hyperindex.log" ;;
                    esac
                done
            '
        ) &
        echo $! > "$STATE/pcs_hyperindex_listener.pid"
        echo "[*] Hyperindex Listener started (PID $(cat $STATE/pcs_hyperindex_listener.pid))."
    fi
}

start_hyperindex_listener

# === BEGIN BODY ===

# === END BODY ===
