#!/data/data/com.termux/files/usr/bin/bash
# PCS Global Termux Sorter
# Walks entire Termux home, sorts into PCS 20 dirs

set -euo pipefail
HOME_DIR="/data/data/com.termux/files/home"
PCS_HOME="$HOME_DIR/PCS"
LOGFILE="$PCS_HOME/logs/termux_sort.log"
mkdir -p "$PCS_HOME/logs"

echo "=== PCS Termux Sorter Run $(date) ===" > "$LOGFILE"

sort_and_move() {
  FILE="$1"
  base=$(basename "$FILE")

  case "$base" in
    *.sh|*.py|*.pl|*.rb|*.js|*.go)
      ~/pcs_auto_normalizer.sh "$FILE"
      dest="scripts"
      ;;
    *.c|*.cpp|*.java|*.rs|*.ts|*.proto) dest="src" ;;
    *.json|*.yaml|*.yml|*.toml|*.conf|*.env|*.template|*.caddyfiletest) dest="configs" ;;
    *.pt|*.bin|*.safetensors) dest="models" ;;
    *.ckpt) dest="checkpoints" ;;
    *.csv|*.tsv|*.db|*.sqlite) dest="datasets" ;;
    *.log|*.err|*.out) dest="logs" ;;
    *.md|*.txt|*.pdf) dest="docs" ;;
    *.pem|*.crt|*.cert|*.key|*.csr|*.chain) dest="assets" ;;
    *.zip|*.tar.gz|*.tgz) dest="tmp" ;;
    *_test.*) dest="tests" ;;
    *) dest="tmp" ;;
  esac

  mkdir -p "$PCS_HOME/$dest"
  mv "$FILE" "$PCS_HOME/$dest/" 2>/dev/null || true
  echo "[MOVE] $FILE -> $dest/" >> "$LOGFILE"
}

# Walk Termux home, exclude PCS itself and Termux system dirs
find "$HOME_DIR" -mindepth 1 -type f \
  ! -path "$PCS_HOME/*" \
  ! -path "$HOME_DIR/usr/*" \
  ! -path "$HOME_DIR/lib/*" \
  ! -path "$HOME_DIR/.termux/*" \
| while read -r f; do
  sort_and_move "$f"
done

echo "=== PCS Termux Sorter Complete $(date) ===" >> "$LOGFILE"
