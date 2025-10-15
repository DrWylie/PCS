#!/data/data/com.termux/files/usr/bin/bash
# PCS full normalize + sort pass

echo "=== PCS Normalize + Sort $(date) ==="

# Normalize every runnable script first
for f in $(find ~/PCS -type f \( -name "*.sh" -o -name "*.py" -o -name "*.pl" -o -name "*.rb" -o -name "*.js" -o -name "*.go" \)); do
  ~/pcs_auto_normalizer.sh "$f"
done

# Then run sorter to classify everything into 20 dirs
~/pcs_auto_sort.sh

echo "=== PCS Normalize + Sort complete ==="
