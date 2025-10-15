#!/data/data/com.termux/files/usr/bin/bash
# PCS Hyperindex AutoSync — unify all rclone drives

LOG="$HOME/PCS/logs/hyperindex_autosync.log"
PCS="$HOME/PCS"

echo "=== PCS Hyperindex AutoSync started: $(date) ===" | tee -a "$LOG"

# detect all configured remotes
REMOTES=$(rclone listremotes 2>/dev/null | sed 's/://')

if [ -z "$REMOTES" ]; then
    echo "[ERROR] No rclone remotes found. Configure with 'rclone config'." | tee -a "$LOG"
    exit 1
fi

echo "[INFO] Found remotes: $REMOTES" | tee -a "$LOG"

# loop through each remote, dedupe, pull, and push
for DRIVE in $REMOTES; do
    echo "=== Processing $DRIVE ===" | tee -a "$LOG"

    echo "[1] Deduplicating $DRIVE..." | tee -a "$LOG"
    rclone dedupe "$DRIVE:" --dedupe-mode oldest --by-hash 2>&1 | tee -a "$LOG"

    echo "[2] Pulling snapshot from $DRIVE..." | tee -a "$LOG"
    rclone copy "$DRIVE:" "$PCS/imports/$DRIVE" --progress 2>&1 | tee -a "$LOG"

    echo "[3] Sorting imported data..." | tee -a "$LOG"
    find "$PCS/imports/$DRIVE" -type f | while read -r FILE; do
        NAME=$(basename "$FILE" | tr '[:upper:]' '[:lower:]')
        if [[ "$NAME" == *".sh" ]]; then
            mkdir -p "$PCS/scripts"
            mv "$FILE" "$PCS/scripts/" 2>/dev/null
            echo "[SORT] $NAME -> scripts" | tee -a "$LOG"
        else
            mkdir -p "$PCS/unsorted"
            mv "$FILE" "$PCS/unsorted/" 2>/dev/null
            echo "[UNSORTED] $NAME" | tee -a "$LOG"
        fi
    done

    echo "[4] Pushing organized data back to $DRIVE..." | tee -a "$LOG"
    rclone sync "$PCS" "$DRIVE:" --progress 2>&1 | tee -a "$LOG"
done

echo "=== PCS Hyperindex AutoSync completed: $(date) ===" | tee -a "$LOG"
