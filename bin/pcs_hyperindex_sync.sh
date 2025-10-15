#!/data/data/com.termux/files/usr/bin/bash
# PCS — Hyperindex Sync & Smart Sort with Live Log Output

LOG=~/PCS/logs/hyperindex_sync.log
DRIVE="Phoenix Drive:/Phoenix/(PCS) Phoenix Crystal Systems"
PCS=~/PCS

echo "=== PCS Hyperindex Sync started: $(date) ===" | tee -a "$LOG"

# --- 1. Global deduplication on Drive ---
echo "[Drive] Global dedupe..." | tee -a "$LOG"
rclone dedupe "$DRIVE" --by-hash --by-size | tee -a "$LOG"

# --- 2. Pull latest Drive snapshot ---
echo "[Drive] Pulling latest snapshot..." | tee -a "$LOG"
rclone copy "$DRIVE" "$PCS/imports" --progress 2>&1 | tee -a "$LOG"

# --- 3. Define 20 canonical directory mappings ---
declare -A MAP=(
 ["core"]="core system matrix kernel boot"
 ["comms"]="comms comm network radio"
 ["hyperindex"]="index brain neural memory"
 ["assets"]="asset stock resource"
 ["library"]="lib doc ref"
 ["synthesis"]="synth evolve build"
 ["backups"]="backup save restore"
 ["archive"]="archive old legacy"
 ["data"]="data dataset csv json"
 ["logs"]="log record trace"
 ["ai"]="ai llm model"
 ["models"]="model weight gguf"
 ["security"]="sec auth key cert"
 ["audit"]="audit verify"
 ["operators"]="operator user personnel"
 ["persistence"]="persist state save"
 ["session"]="session runtime active"
 ["environment"]="env config systemd"
 ["systems"]="system control daemon"
 ["temp"]="tmp temp cache"
)

# --- 4. Sort every imported file into canonical folders ---
echo "[Sort] Beginning classification cycle..." | tee -a "$LOG"
for FILE in $(find "$PCS/imports" -type f 2>/dev/null); do
    NAME=$(basename "$FILE" | tr '[:upper:]' '[:lower:]')
    MOVED=false
    for DIR in "${!MAP[@]}"; do
        for KEY in ${MAP[$DIR]}; do
            if [[ "$NAME" == *"$KEY"* ]]; then
                mkdir -p "$PCS/$DIR"
                mv "$FILE" "$PCS/$DIR/" 2>/dev/null
                echo "[SORT] $NAME -> $DIR" | tee -a "$LOG"
                MOVED=true
                break 2
            fi
        done
    done
    if [ "$MOVED" = false ]; then
        mkdir -p "$PCS/unsorted"
        mv "$FILE" "$PCS/unsorted/" 2>/dev/null
        echo "[UNSORTED] $NAME" | tee -a "$LOG"
    fi
done

# --- 5. Push organized structure back to Drive ---
echo "[Drive] Pushing organized structure..." | tee -a "$LOG"
rclone sync "$PCS" "$DRIVE" --progress 2>&1 | tee -a "$LOG"

# --- 6. Final log output ---
echo "=== PCS Hyperindex Sync completed: $(date) ===" | tee -a "$LOG"
