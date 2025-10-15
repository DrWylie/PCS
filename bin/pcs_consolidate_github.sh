#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS GitHub Consolidation + Cleanup

PCS_DIR="$HOME/PCS"
LOG_DIR="$PCS_DIR/logs"
mkdir -p "$LOG_DIR"

cd "$PCS_DIR" || exit 1
echo "[PCS] GitHub consolidation started: $(date)" | tee -a "$LOG_DIR/github_consolidate.log"

# --- 1. Delete old logs and temp files ---
find "$PCS_DIR" -type f \( -name "*.log" -o -name "*.tmp" -o -name "*.bak" \) -delete

# --- 2. Git cleanup ---
git fetch --all --prune | tee -a "$LOG_DIR/github_consolidate.log"
git gc --prune=now --aggressive | tee -a "$LOG_DIR/github_consolidate.log"
git fsck --full | tee -a "$LOG_DIR/github_consolidate.log"

# --- 3. Deduplicate scripts by checksum (keep newest) ---
fdupes -rNd "$PCS_DIR" >> "$LOG_DIR/github_dedup.log" 2>/dev/null

git add .
git commit -m "GitHub mirror consolidation $(date)" || true
git push origin main | tee -a "$LOG_DIR/github_consolidate.log"

echo "[PCS] GitHub consolidation complete." | tee -a "$LOG_DIR/github_consolidate.log"

# === BEGIN BODY ===

# === END BODY ===
