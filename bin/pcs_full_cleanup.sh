#!/data/data/com.termux/files/usr/bin/bash
# pcs_full_cleanup.sh
# Smart cleanup and dedupe for PCS

PCS_HOME="$HOME/PCS"
LOGDIR="$PCS_HOME/logs"
TMPDIR="$HOME/tmp"
mkdir -p "$LOGDIR" "$TMPDIR"
LOGFILE="$LOGDIR/cleanup_$(date +%Y%m%d_%H%M%S).log"

echo "=== PCS Full Cleanup $(date) ===" | tee "$LOGFILE"

# 1) Deduplicate by hash (keep newest)
echo "[Dedup] Scanning for duplicates..." | tee -a "$LOGFILE"
find "$PCS_HOME" -type f -size +1k -print0 | xargs -0 md5sum 2>/dev/null | sort > "$TMPDIR/pcs_hashes.txt"

prev_hash=""
prev_file=""
while IFS= read -r line; do
    hash=$(echo "$line" | awk '{print $1}')
    file=$(echo "$line" | cut -d' ' -f3-)
    if [ "$hash" == "$prev_hash" ]; then
        newer=$(ls -t "$file" "$prev_file" 2>/dev/null | head -n1)
        if [ "$newer" == "$file" ]; then
            echo "[Remove dup] $prev_file" | tee -a "$LOGFILE"
            rm -f "$prev_file"
            prev_file="$file"
        else
            echo "[Remove dup] $file" | tee -a "$LOGFILE"
            rm -f "$file"
        fi
    else
        prev_hash="$hash"
        prev_file="$file"
    fi
done < "$TMPDIR/pcs_hashes.txt"

# 2) Keep only last 5 logs
echo "[Logs] Trimming old logs..." | tee -a "$LOGFILE"
find "$LOGDIR" -type f -name "*.log" -printf "%T@ %p\n" | sort -nr | awk 'NR>5 {print $2}' | while read -r f; do
    echo "[Remove old log] $f" | tee -a "$LOGFILE"
    rm -f "$f"
done

# 3) Remove backups and temp files
echo "[Temp] Removing backups (*.bak *.tmp *.swp *~)..." | tee -a "$LOGFILE"
find "$PCS_HOME" \( -name "*.bak" -o -name "*.tmp" -o -name "*.swp" -o -name "*~" \) -type f -print -delete | tee -a "$LOGFILE"

# 4) Purge cache-like folders
echo "[Cache] Removing cache and residual directories..." | tee -a "$LOGFILE"
rm -rf "$PCS_HOME"/{__pycache__,.cache,.git,tmp,Temp,temp,downloads/imports} 2>/dev/null

# 5) Space summary
echo "[Check] Disk usage after cleanup:" | tee -a "$LOGFILE"
du -sh "$PCS_HOME" | tee -a "$LOGFILE"
df -h | tee -a "$LOGFILE"

echo "=== Cleanup Complete ===" | tee -a "$LOGFILE"
