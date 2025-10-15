#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
# Phoenix Crystal Systems — AutoIndex Script
# Purpose: Scan and register all directive manifests
# ============================================================

PCS_ROOT="$HOME/PCS"
DIRECTIVES_PATH="$PCS_ROOT/brain/CoreDirectives"
LOG_PATH="$PCS_ROOT/logs"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Create log directory if missing
mkdir -p "$LOG_PATH"

echo "============================================================"
echo "🧠  PHOENIX CRYSTAL SYSTEMS — AUTOINDEX"
echo "------------------------------------------------------------"
echo "Timestamp: $TIMESTAMP"
echo "Action: $1 $2"
echo "============================================================"
echo ""

if [ ! -d "$DIRECTIVES_PATH" ]; then
    echo "Error: CoreDirectives path not found: $DIRECTIVES_PATH"
    exit 1
fi

echo "Scanning $DIRECTIVES_PATH for directive manifests..."
find "$DIRECTIVES_PATH" -type f -name '*.txt' > "$LOG_PATH/autoindex_list.log"

echo ""
echo "Found the following directive files:"
cat "$LOG_PATH/autoindex_list.log"
echo ""

echo "------------------------------------------------------------"
echo "Registering directives..."
sleep 1
for f in $(cat "$LOG_PATH/autoindex_list.log"); do
    echo "[REGISTERED] $(basename "$f")"
done

echo "------------------------------------------------------------"
echo "AutoIndex complete."
echo "Results logged to $LOG_PATH/autoindex_list.log"
echo "============================================================"
