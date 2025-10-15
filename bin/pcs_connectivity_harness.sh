#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS Connectivity Harness - Mesh, Satellite, External

LOG=~/PCS/logs/pcs_connectivity_harness.log
mkdir -p ~/PCS/logs

echo "=== PCS Connectivity Harness ===" | tee -a "$LOG"
date | tee -a "$LOG"

# 1. Mesh Uplink
echo "[*] Testing Mesh Uplink..." | tee -a "$LOG"
if bash ~/PCS/bin/pcs_mesh_uplink.sh >> "$LOG" 2>&1; then
    echo "   ✓ Mesh uplink OK" | tee -a "$LOG"
else
    echo "   ✗ Mesh uplink FAILED" | tee -a "$LOG"
fi

# 2. Satellite Uplink
echo "[*] Testing Satellite Uplink..." | tee -a "$LOG"
if bash ~/PCS/bin/pcs_satellite_uplink.sh >> "$LOG" 2>&1; then
    echo "   ✓ Satellite uplink OK" | tee -a "$LOG"
else
    echo "   ✗ Satellite uplink FAILED" | tee -a "$LOG"
fi

# 3. External Linker
echo "[*] Testing External Linker..." | tee -a "$LOG"
if bash ~/PCS/bin/pcs_external_linker.sh >> "$LOG" 2>&1; then
    echo "   ✓ External linker OK" | tee -a "$LOG"
else
    echo "   ✗ External linker FAILED" | tee -a "$LOG"
fi

echo "[*] Connectivity harness complete." | tee -a "$LOG"

# === BEGIN BODY ===

# === END BODY ===
