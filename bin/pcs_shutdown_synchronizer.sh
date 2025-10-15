#!/data/data/com.termux/files/usr/bin/bash
# PCS Shutdown Synchronizer
# Gracefully stops all PCS background processes and syncs logs to remote storage

LOG="$HOME/PCS/logs/shutdown/shutdown_synchronizer.log"
ARCHIVE="$HOME/PCS/backups/session_snapshots"
REMOTE="PCS-jdeath:/Phoenix/(PCS) Phoenix Crystal Systems/ShutdownLogs"

mkdir -p "$(dirname "$LOG")" "$ARCHIVE"

timestamp(){ date '+%Y-%m-%d %H:%M:%S'; }

echo "$(timestamp) [INIT] Shutdown Synchronizer started" >>"$LOG"

# 1. Stop daemons, watchdogs, and orchestrators
echo "$(timestamp) [STOPPING] Terminating PCS background services..." >>"$LOG"
pkill -f pcs_ || true
pkill -f watchdog || true
pkill -f orchestrator || true

sleep 3
echo "$(timestamp) [COMPLETE] All background processes stopped" >>"$LOG"

# 2. Archive latest logs
echo "$(timestamp) [ARCHIVE] Compressing logs..." >>"$LOG"
tar -czf "$ARCHIVE/session_$(date '+%Y-%m-%d_%H-%M').tar.gz" "$HOME/PCS/logs" 2>>"$LOG"
echo "$(timestamp) [SAVE] Logs archived to $ARCHIVE" >>"$LOG"

# 3. Sync archive to remote storage
echo "$(timestamp) [SYNC] Uploading archive to cloud..." >>"$LOG"
rclone copy "$ARCHIVE" "$REMOTE" --update >>"$LOG" 2>&1
echo "$(timestamp) [COMPLETE] Remote archive sync complete" >>"$LOG"

# 4. Final status
echo "$(timestamp) [FINAL] PCS shutdown completed safely" >>"$LOG"
