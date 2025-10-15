#!/data/data/com.termux/files/usr/bin/bash
# PCS PID Registry Daemon
# Maintains a live registry of all active daemon PIDs

REGFILE="$HOME/PCS/logs/daemons/pid_registry.txt"
timestamp(){ date '+%Y-%m-%d %H:%M:%S'; }

mkdir -p "$(dirname "$REGFILE")"
echo "$(timestamp) [INIT] PID Registry online" >>"$REGFILE"

case "$1" in
  register)
    echo "$(timestamp) [REGISTER] $2 (PID $$)" >>"$REGFILE"
    ;;
  list)
    echo "$(timestamp) [LIST] Active processes" >>"$REGFILE"
    ps -A | grep pcs_ >>"$REGFILE"
    ;;
  clear)
    echo "$(timestamp) [CLEAR] Registry reset" >"$REGFILE"
    ;;
  *)
    echo "$(timestamp) [HELP] Usage: $0 {register <name>|list|clear}" >>"$REGFILE"
    ;;
esac
