#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# === Phoenix Crystal Systems (PCS) Unified Launcher ===

LOG=~/PCS/logs/unified.log
mkdir -p ~/PCS/logs

echo "=== PCS Unified Launcher ===" >> "$LOG"
echo "Started at $(date)" >> "$LOG"

# --- Autostart ---
~/PCS/bin/pcs_autostart.sh >> "$LOG" 2>&1

# --- Menu Loop ---
while true; do
    clear
    echo "==== Phoenix Crystal Systems (PCS) ===="
    echo "1. Local PCS Chat"
    echo "2. System Health"
    echo "3. Hyperindex Diagnostics"
    echo "4. Auto Evolution Loop"
    echo "5. QCCN Mesh Status"
    echo "6. Secure Inbox"
    echo "7. Python Dev Shell"
    echo "8. Exit"
    echo "---------------------------------------"
    read -p "Select an option [1-8]: " choice

    case "$choice" in
        1) python3 ~/PCS/pcs_chat.py ;;
        2) ~/PCS/bin/pcs_status.sh ;;
        3) ~/PCS/bin/pcs_status_report.sh ;;
        4) tail -f ~/PCS/logs/autostart.log ;;
        5) tail -f ~/PCS/logs/qccn.log ;;
        6) tail -f ~/PCS/logs/inbox_secure.log ;;
        7) python3 ;;
        8) echo "[PCS] Exiting Unified Launcher" | tee -a "$LOG"; exit 0 ;;
        *) echo "Invalid option" ;;
    esac
    read -p "Press Enter to return to menu..."
done

# === BEGIN BODY ===

# === END BODY ===
