#!/data/data/com.termux/files/usr/bin/bash
# Phoenix Manual Update Trigger — initiates full synthesis when invoked

LOG="$HOME/PCS/logs/manual_update_trigger.log"
FACTORY="$HOME/PCS/brain/AI/Phoenix/factory"

echo "=== MANUAL UPDATE TRIGGER $(date) ===" | tee -a "$LOG"

# Run full synthesis sequence
bash "$FACTORY/decomposition_scanner.sh"     >>"$LOG" 2>&1
bash "$FACTORY/evaluation_module.sh"         >>"$LOG" 2>&1
bash "$FACTORY/synthesis_integrator.sh"      >>"$LOG" 2>&1
bash "$FACTORY/adaptation_engine.sh"         >>"$LOG" 2>&1

echo "[✓] Manual update cycle complete. Phoenix fully synchronized." | tee -a "$LOG"
