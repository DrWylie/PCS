#!/data/data/com.termux/files/usr/bin/bash
# pcs_auto_logger.sh Automatically create and maintain 
# logs for every executed PCS script
LOGROOT="$HOME/PCS/logs/runtime" mkdir -p "$LOGROOT"
# Register trap to catch all process starts
log_exec() { local script="$1" local timestamp 
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ") local 
    logfile="$LOGROOT/$(basename "$script").log" echo 
    "[$timestamp] [START] $script (PID $$)" >> 
    "$logfile"
    # Execute and stream output
    bash "$script" >> "$logfile" 2>&1 local code=$? 
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ") echo 
    "[$timestamp] [END] $script exit=$code" >> 
    "$logfile"
}
# Intercept each PCS script call
pcs_run() { local script="$1" if [ ! -f "$script" ]; 
    then
        echo "[PCS-AutoLogger] File not found: 
        $script" return 1
    fi log_exec "$script"
}
# Watcher: attach to all executables in PCS tree
while true; do find "$HOME/PCS" -type f -perm /111 
    -name "*.sh" 2>/dev/null | while read -r f; do
        inotifywait -qq -e open "$f" 2>/dev/null && 
        pcs_run "$f" &
    done sleep 2 done
