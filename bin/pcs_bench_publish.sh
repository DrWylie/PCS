#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
chmod +x ~/PCS/bin/pcs_bench_publish.sh
~/PCS/bin/pcs_bench_publish.sh
jq . ~/PCS/logs/bench/summary_latest.json#!/data/data/com.termux/files/usr/bin/bash
# PCS Benchmark Publisher - Unified + Safe Defaults

LOG_DIR=~/PCS/logs/bench
OUT_FILE=$LOG_DIR/summary_latest.json

# Helper: get newest file by prefix
latest_file() {
    prefix=$1
    ls -1t "$LOG_DIR/${prefix}"*.json 2>/dev/null | head -n 1
}

# Helper: extract a key safely
extract() {
    file=$1
    key=$2
    default=$3
    if [ -f "$file" ]; then
        jq -r ".$key // \"$default\"" "$file" 2>/dev/null
    else
        echo "$default"
    fi
}

# Find most recent benchmark files
ARC_FILE=$(latest_file arc_subset)
MMLU_FILE=$(latest_file mmlu_mini)
GSM8K_FILE=$(latest_file gsm8k_lite)

# Extract values with safe defaults
ARC_DATE=$(extract "$ARC_FILE" date "null")
MMLU_DATE=$(extract "$MMLU_FILE" date "null")
GSM8K_DATE=$(extract "$GSM8K_FILE" timestamp "null")
GSM8K_SCORE=$(extract "$GSM8K_FILE" score_pct "0")

# Normalize empty → null
[ -z "$ARC_DATE" ] && ARC_DATE="null"
[ -z "$MMLU_DATE" ] && MMLU_DATE="null"
[ -z "$GSM8K_DATE" ] && GSM8K_DATE="null"
[ -z "$GSM8K_SCORE" ] && GSM8K_SCORE="0"

# Write JSON object
cat > "$OUT_FILE" <<EOF
{
  "arc_subset": {
    "benchmark": "arc_subset",
    "date": $ARC_DATE,
    "results": []
  },
  "mmlu_mini": {
    "benchmark": "mmlu_mini",
    "date": $MMLU_DATE,
    "results": []
  },
  "gsm8k_lite": {
    "benchmark": "gsm8k_lite",
    "timestamp": $GSM8K_DATE,
    "score_pct": $GSM8K_SCORE
  }
}
EOF

# Debug: show raw JSON
echo "----- DEBUG: JSON before validation -----"
cat "$OUT_FILE"
echo "-----------------------------------------"

# Validate JSON
if jq empty "$OUT_FILE" 2>/dev/null; then
    echo "[✓] Wrote consolidated benchmark summary: $OUT_FILE"
else
    echo "[✗] Error: Invalid JSON, removing $OUT_FILE"
    rm -f "$OUT_FILE"
    exit 1
fi

# === BEGIN BODY ===

# === END BODY ===
