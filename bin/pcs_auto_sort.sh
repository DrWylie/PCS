#!/data/data/com.termux/files/usr/bin/bash
# PCS Auto Sorter — classify, normalize, move all files into 20 dirs

set -euo pipefail
PCS_HOME="$HOME/PCS"
LOGFILE="$PCS_HOME/logs/auto_organizer.log"
mkdir -p "$PCS_HOME/logs"

echo "=== PCS Auto Sorter Run $(date) ===" > "$LOGFILE"

sort_and_move() {
  FILE="$1"
  base=$(basename "$FILE")

  case "$base" in
    *.sh|*.py|*.pl|*.rb|*.js|*.go)
      ~/pcs_auto_normalizer.sh "$FILE"
      dest="scripts"
      ;;
    *.c|*.cpp|*.java|*.rs|*.ts) dest="src" ;;
    *.json|*.yaml|*.yml|*.toml|*.conf|*.env) dest="configs" ;;
    *.pt|*.bin|*.safetensors) dest="models" ;;
    *.ckpt) dest="checkpoints" ;;
    *.csv|*.tsv|*.db|*.sqlite) dest="datasets" ;;
    *.log|*.err|*.out) dest="logs" ;;
    *.md|*.txt|*.pdf) dest="docs" ;;
    *) dest="tmp" ;;
  esac

  mkdir -p "$PCS_HOME/$dest"
  mv "$FILE" "$PCS_HOME/$dest/" 2>/dev/null || true
  echo "[MOVE] $FILE -> $dest/" >> "$LOGFILE"
}

# Walk all files not already in the 20 dirs
find "$PCS_HOME" -mindepth 1 -type f | while read -r f; do
  case "$f" in
    */bin/*|*/src/*|*/configs/*|*/scripts/*|*/models/*|*/checkpoints/*|*/data/*|*/datasets/*|*/brain/*|*/arrays/*|*/agents/*|*/assets/*|*/imports/*|*/exports/*|*/logs/*|*/tests/*|*/docs/*|*/results/*|*/tmp/*|*/approved/*)
      continue ;; # skip files already sorted
    *) sort_and_move "$f" ;;
  esac
done

echo "=== PCS Auto Sorter Complete $(date) ===" >> "$LOGFILE"
