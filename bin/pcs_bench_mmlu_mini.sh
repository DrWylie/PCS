#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
LOG=~/PCS/logs/bench/mmlu_mini_$(date +%Y%m%d_%H%M%S).json
MODEL_BIN="${MODEL_BIN:-~/PCS/models/local_llm.sh}"   # <-- point to your chat runner

# 20 quick multiple-choice Qs (inline to avoid downloads)
QUESTIONS=(
"Q: Which planet is known as the Red Planet? Choices: A) Venus B) Mars C) Jupiter D) Mercury Answer:"
"Q: In computing, what does RAM stand for? Choices: A) Readily Available Memory B) Random Access Memory C) Runtime Active Memory D) Rapid Access Module Answer:"
"Q: DNA stands for? Choices: A) Deoxyribonucleic Acid B) Dioxyribonucleic Acid C) Deoxyriboneucleic Acid D) Dioxyribosenucleic Acid Answer:"
"Q: Largest ocean? Choices: A) Atlantic B) Indian C) Pacific D) Arctic Answer:"
"Q: 2^5 equals? Choices: A) 16 B) 32 C) 64 D) 128 Answer:"
"Q: HTTP default port? Choices: A) 80 B) 21 C) 22 D) 25 Answer:"
"Q: Who proposed relativity? Choices: A) Newton B) Einstein C) Maxwell D) Planck Answer:"
"Q: H2O is? Choices: A) Hydrogen Peroxide B) Water C) Oxygen D) Helium Answer:"
"Q: CPU stands for? Choices: A) Central Processing Unit B) Core Processing Unit C) Central Program Unit D) Compute Processing Unit Answer:"
"Q: Prime number? Choices: A) 9 B) 15 C) 21 D) 23 Answer:"
"Q: Hemoglobin carries? Choices: A) Oxygen B) Nitrogen C) Carbon D) Glucose Answer:"
"Q: SQL means? Choices: A) Sequential Query Lang. B) Structured Query Lang. C) Server Query Lang. D) Simple Query Lang. Answer:"
"Q: SSL/TLS uses? Choices: A) Encryption B) Compression C) Scheduling D) Paging Answer:"
"Q: IPv4 bits? Choices: A) 16 B) 32 C) 48 D) 128 Answer:"
"Q: Binary of 5? Choices: A) 100 B) 101 C) 110 D) 111 Answer:"
"Q: pH<7 is? Choices: A) Neutral B) Acidic C) Basic D) Isotonic Answer:"
"Q: Photosynthesis occurs in? Choices: A) Mitochondria B) Chloroplasts C) Nucleus D) Ribosomes Answer:"
"Q: Python list literal? Choices: A) {} B) [] C) () D) <> Answer:"
"Q: AES is? Choices: A) Hash B) Block cipher C) Stream cipher D) MAC Answer:"
"Q: GPU best for? Choices: A) I/O B) Branching C) SIMD compute D) Storage Answer:"
)

ANS=("B" "B" "A" "C" "B" "A" "B" "B" "A" "D" "A" "B" "A" "B" "B" "B" "B" "B" "B" "C")

correct=0
total=${#QUESTIONS[@]}

printf '{ "benchmark":"mmlu_mini","date":"%s","results":[' "$(date -Iseconds)" > "$LOG"
for i in $(seq 0 $((total-1))); do
  q="${QUESTIONS[$i]}"
  gt="${ANS[$i]}"
  # MODEL_BIN should print a single letter A/B/C/D as the answer (trim to first matching letter)
  raw="$("$MODEL_BIN" "$q" 2>/dev/null | tr -d '\r' | head -n1)"
  pred=$(printf "%s" "$raw" | sed -n 's/.*\([ABCD]\).*/\1/p')
  [ -z "${pred:-}" ] && pred="NA"
  ok="false"; [ "$pred" = "$gt" ] && ok="true" && correct=$((correct+1))
  printf '{"q":%d,"pred":"%s","gt":"%s","correct":%s}' "$((i+1))" "$pred" "$gt" "$ok" >> "$LOG"
  [ "$i" -lt $((total-1)) ] && printf ',' >> "$LOG"
done
printf '], "score_raw":%d, "score_pct":%.2f }' "$correct" "$(awk -v c="$correct" -v t="$total" 'BEGIN{printf 100.0*c/t}')">> "$LOG"
echo
echo "[*] MMLU-mini: $correct/$total ($(awk -v c="$correct" -v t="$total" 'BEGIN{printf 100.0*c/t}')%)"
echo "[*] Saved: $LOG"

# === BEGIN BODY ===

# === END BODY ===
