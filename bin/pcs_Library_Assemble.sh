#!/data/data/com.termux/files/usr/bin/bash
# PCS full normalize + sort + bracket pass with logging + summary

LOG="$HOME/PCS/logs/normalize_sort_bracket.log"
echo "=== PCS Normalize + Sort + Bracket $(date) ===" | tee -a "$LOG"

count_norm=0
count_sort=0
count_bracket=0
count_err=0

# Step 1: Normalize every runnable script
find ~/PCS -type f \( -name "*.sh" -o -name "*.py" -o -name "*.pl" -o -name "*.rb" -o -name "*.js" -o -name "*.go" \) | while read -r f; do
  echo "[Normalize] $f" | tee -a "$LOG"
  if ~/pcs_auto_normalizer.sh "$f" >> "$LOG" 2>&1; then
    count_norm=$((count_norm+1))
  else
    count_err=$((count_err+1))
  fi
done

# Step 2: Sort everything into dirs
echo "[Sort] Running pcs_auto_sort.sh" | tee -a "$LOG"
if ~/pcs_auto_sort.sh >> "$LOG" 2>&1; then
  count_sort=$((count_sort+1))
else
  count_err=$((count_err+1))
fi

# Step 3: Bracketize all shell scripts recursively
echo "[Bracket] Running pcs_auto_brackets.sh" | tee -a "$LOG"
if ~/pcs_auto_brackets.sh -a ~/PCS >> "$LOG" 2>&1; then
  count_bracket=$((count_bracket+1))
else
  count_err=$((count_err+1))
fi

echo "=== PCS Normalize + Sort + Bracket complete ===" | tee -a "$LOG"
echo "Summary: Normalized=$count_norm | Sorted=$count_sort | Bracketized=$count_bracket | Errors=$count_err" | tee -a "$LOG"
