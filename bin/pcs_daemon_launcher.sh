#!/data/data/com.termux/files/usr/bin/bash
# PCS — Sovereign Daemon Launcher

clear
echo "====================================================="
echo " 🧠 PHOENIX CRYSTAL SYSTEMS — DAEMON LAUNCH SEQUENCE"
echo "====================================================="
echo "Timestamp: $(date)"
echo ""

# Supervisor first
if [ -f ~/PCS/daemons/pcs_master_supervisor_daemon.sh ]; then
  echo "[+] Launching Master Supervisor..."
  nohup bash ~/PCS/daemons/pcs_master_supervisor_daemon.sh >/dev/null 2>&1 &
fi

# Core operational daemons
for d in pcs_heartbeat_daemon.sh pcs_ingest_daemon.sh pcs_synthesis_daemon.sh; do
  if [ -f ~/PCS/daemons/$d ]; then
    echo "[+] Launching $d..."
    nohup bash ~/PCS/daemons/$d >/dev/null 2>&1 &
  fi
done

# Maintenance daemons
for d in pcs_autobackup_daemon.sh pcs_autopurge_daemon.sh pcs_autoclean_daemon.sh pcs_autosync_daemon.sh pcs_autodefrag_daemon.sh pcs_errorrepair_daemon.sh pcs_update_daemon.sh pcs_guardian_daemon.sh; do
  if [ -f ~/PCS/daemons/$d ]; then
    echo "[+] Launching $d..."
    nohup bash ~/PCS/daemons/$d >/dev/null 2>&1 &
  fi
done

echo ""
echo "✅ All detected daemons launched."
echo "====================================================="
