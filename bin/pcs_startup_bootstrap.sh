#!/data/data/com.termux/files/usr/bin/bash
# PCS Startup Bootstrap
# Launches all critical background services on Termux startup

LOG="$HOME/PCS/logs/bootstrap/startup_bootstrap.log"
mkdir -p "$(dirname "$LOG")"

timestamp(){ date '+%Y-%m-%d %H:%M:%S'; }

echo "$(timestamp) [INIT] Startup Bootstrap triggered" >>"$LOG"

# Core Daemons
for d in \
  pcs_pid_registry.sh \
  pcs_synthesis_daemon.sh \
  pcs_autoindex_daemon.sh \
  pcs_event_intelligence_relay.sh \
  pcs_audit_digest.sh \
  pcs_backup_rotation.sh \
  pcs_metrics_aggregator.sh; do
  if [ -f "$HOME/PCS/daemons/$d" ]; then
    bash "$HOME/PCS/daemons/$d" > "$HOME/PCS/logs/daemons/${d%.sh}.log" 2>&1 &
    echo "$(timestamp) [STARTED] Daemon: $d" >>"$LOG"
  fi
done

# Watchdogs
for w in \
  autoheal_watchdog.sh \
  autoevolve_watchdog.sh \
  sentinel_watchdog.sh; do
  if [ -f "$HOME/PCS/watchdogs/$w" ]; then
    bash "$HOME/PCS/watchdogs/$w" > "$HOME/PCS/logs/watchdogs/${w%.sh}.log" 2>&1 &
    echo "$(timestamp) [STARTED] Watchdog: $w" >>"$LOG"
  fi
done

# Orchestrators
for o in \
  autosync_orchestrator.sh \
  autoheal_reinforcement.sh \
  hyperindex_builder.sh; do
  if [ -f "$HOME/PCS/orchestrators/$o" ]; then
    bash "$HOME/PCS/orchestrators/$o" > "$HOME/PCS/logs/orchestrators/${o%.sh}.log" 2>&1 &
    echo "$(timestamp) [STARTED] Orchestrator: $o" >>"$LOG"
  fi
done

echo "$(timestamp) [COMPLETE] Startup Bootstrap finished launching PCS services" >>"$LOG"
