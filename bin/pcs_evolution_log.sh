#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
# Phoenix Crystal Systems — Continuous Evolutionary Log
# Tracks and appends incremental improvements line by line
# ============================================================

LOG="$HOME/PCS/logs/evolutionary_log.txt"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Create log if it doesn't exist
mkdir -p "$(dirname "$LOG")"
touch "$LOG"

# Collect simple metrics
CPU_USE=$(top -n 1 | grep -m 1 "CPU" | awk '{print $2}')
MEM_USE=$(free -m | awk 'NR==2{printf "%sMB (%.2f%%)", $4, $4*100/$2 }')
FILES=$(find "$HOME/PCS" -type f | wc -l)
DIRECTIVES=$(find "$HOME/PCS/brain/CoreDirectives" -type f -name '*.txt' | wc -l)

# Append single-line evolutionary record
echo "$TIMESTAMP | CPU:$CPU_USE | MEM:$MEM_USE | Files:$FILES | Directives:$DIRECTIVES | Event: $1" >> "$LOG"

echo "Evolution log updated. Entry appended to $(basename "$LOG")"
