#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS Mesh Uplink Test (Hyperindex-driven)

LOG=~/PCS/logs/pcs_mesh_uplink.log
NODELIST=~/PCS/state/hyperindex_nodes.list

mkdir -p ~/PCS/logs ~/PCS/state

echo "=== PCS Mesh Uplink Test ===" | tee -a "$LOG"
date | tee -a "$LOG"

if [[ ! -f "$NODELIST" ]]; then
    echo "[!] No Hyperindex node list found at $NODELIST" | tee -a "$LOG"
    echo "[*] Using fallback peers (8.8.8.8 / 1.1.1.1)" | tee -a "$LOG"
    PEERS=("8.8.8.8" "1.1.1.1")
else
    echo "[*] Loading peers from $NODELIST" | tee -a "$LOG"
    mapfile -t PEERS < "$NODELIST"
fi

FAILCOUNT=0

for peer in "${PEERS[@]}"; do
    echo "[*] Pinging $peer..." | tee -a "$LOG"
    if ping -c 1 -W 2 "$peer" >/dev/null 2>&1; then
        echo "   ✓ $peer reachable" | tee -a "$LOG"
    else
        echo "   ✗ $peer unreachable" | tee -a "$LOG"
        ((FAILCOUNT++))
    fi
done

if [[ $FAILCOUNT -gt 0 ]]; then
    echo "[!] Mesh uplink completed with $FAILCOUNT failures." | tee -a "$LOG"
    exit 1
else
    echo "[*] Mesh uplink fully operational." | tee -a "$LOG"
    exit 0
fi

# === BEGIN BODY ===

# === END BODY ===
