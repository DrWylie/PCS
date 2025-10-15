#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
LOG=~/PCS/logs/bench/arc_subset_$(date +%Y%m%d_%H%M%S).json
MODEL_BIN="${MODEL_BIN:-~/PCS/models/local_llm.sh}"

# 10 reasoning Qs, free-form; we judge exact-match tokens (simple but consistent)
declare -a PROMPTS=(
"Q: If all Bloops are Razzies and all Razzies are Lazzies, are all Bloops definitely Lazzies? Answer yes/no:"
"Q: A train travels 60 mph for 1.5 hours and 40 mph for 0.5 hours. Total distance?"
"Q: Fill the sequence: 2, 4, 8, 16, __"
"Q: If today is Tuesday, what day will it be in 100 days? (Mon/Tue/Wed/Thu/Fri/Sat/Sun)"
"Q: Simplify: If x=3, y=2, compute 2x^2 + 3y:"
"Q: Short proof: If n is even, then n^2 is even. One-line reasoning (yes/no + reason):"
"Q: Convert 0.125 to a fraction in lowest terms:"
"Q: A rectangle has area 48 and width 6. Height?"
"Q: Reasoning: If A>B and B>C, then A>C? (yes/no)"
"Q: What is the derivative of x^2 ?"
)
declare -a ANSWERS=("yes" "110" "32" "Thu" "2*9 + 3*2 = 18 + 6 = 24 => 24" "yes" "1/8" "8" "yes" "2x")

correct=0
total=${#PROMPTS[@]}
printf '{ "benchmark":"arc_subset","date":"%s","results":[' "$(date -Iseconds)" > "$LOG"

for i in $(seq 0 $((total-1))); do
  q="${PROMPTS[$i]}"; gt="${ANSWERS[$i]}"
  raw="$("$MODEL_BIN" "$q" 2>/dev/null | tr '[:upper:]' '[:lower:]' | tr -d '\r')"
  pred=$(echo "$raw" | head -n1 | sed 's/[^a-z0-9\/\-\+ ]//g' | sed 's/  */ /g' | sed 's/^ *//;s/ *$//')
  # admit a few exact tokens
  ok="false"
  case $i in
    0|8) [[ "$pred" =~ ^yes ]] && ok="true" ;;
    1) [[ "$pred" =~ (^|[^0-9])110([^0-9]|$) ]] && ok="true" ;;
    2) [[ "$pred" =~ (^|[^0-9])32([^0-9]|$) ]] && ok="true" ;;
    3) [[ "$pred" =~ thu ]] && ok="true" ;;
    4) [[ "$pred" =~ 24 ]] && ok="true" ;;
    5) [[ "$pred" =~ ^yes ]] && ok="true" ;;
    6) [[ "$pred" =~ 1/8 ]] && ok="true" ;;
    7) [[ "$pred" =~ (^|[^0-9])8([^0-9]|$) ]] && ok="true" ;;
    9) [[ "$pred" =~ 2x ]] && ok="true" ;;
  esac
  [ "$ok" = "true" ] && correct=$((correct+1))
  printf '{"q":%d,"pred":"%s","gt":"%s","correct":%s}' "$((i+1))" "$(echo "$pred" | sed 's/"/\\"/g')" "$(echo "$gt" | sed 's/"/\\"/g')" "$ok" >> "$LOG"
  [ "$i" -lt $((total-1)) ] && printf ',' >> "$LOG"
done

printf '], "score_raw":%d, "score_pct":%.2f }' "$correct" "$(awk -v c="$correct" -v t="$total" 'BEGIN{printf 100.0*c/t}')">> "$LOG"
echo
echo "[*] ARC-subset: $correct/$total ($(awk -v c="$correct" -v t="$total" 'BEGIN{printf 100.0*c/t}')%)"
echo "[*] Saved: $LOG"

# === BEGIN BODY ===

# === END BODY ===
