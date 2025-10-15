#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
# PCS Weight Fusion Engine — merges compatible model weights into one unified tensor base
# Location: ~/PCS/bin/pcs_weight_fusion.sh

LOG="$HOME/PCS/logs/fusion.log"
FUSED_DIR="$HOME/PCS/brain/AI/Phoenix/models/fused"
TMP_DIR="$HOME/PCS/tmp/fusion"
mkdir -p "$TMP_DIR" "$FUSED_DIR"

echo "=== PCS Weight Fusion Engine $(date) ===" | tee -a "$LOG"

# Step 1: Find all known model weight files
echo "[SCAN] Searching for model weights..." | tee -a "$LOG"
find ~/PCS -type f \( -name "*.gguf" -o -name "*.bin" -o -name "*.pth" -o -name "*.safetensors" \) > "$TMP_DIR/model_list.txt"

# Step 2: Convert all weights to NumPy-compatible .npy (requires Python + numpy + torch if installed)
echo "[CONVERT] Normalizing models to .npy format..." | tee -a "$LOG"
while read -r MODEL; do
  NAME=$(basename "$MODEL")
  BASE="${NAME%.*}"
  echo "  - Converting $MODEL" | tee -a "$LOG"

  python - <<EOF 2>>"$LOG"
import torch, numpy as np, os, sys
model_path = "$MODEL"
base = os.path.join("$TMP_DIR", "$BASE.npy")
try:
    if model_path.endswith(".bin"):
        arr = np.fromfile(model_path, dtype=np.float32)
    elif model_path.endswith(".safetensors"):
        from safetensors.numpy import load_file
        arr = load_file(model_path)
    elif model_path.endswith(".pth"):
        arr = torch.load(model_path, map_location="cpu")
    else:
        arr = np.fromfile(model_path, dtype=np.float16)
    np.save(base, arr)
except Exception as e:
    print("Conversion failed:", e)
EOF
done < "$TMP_DIR/model_list.txt"

# Step 3: Fuse compatible arrays (averaging)
echo "[FUSION] Combining arrays..." | tee -a "$LOG"
python - <<'EOF' 2>>"$LOG"
import os, numpy as np, glob, datetime
tmp_dir = os.path.expanduser("~/PCS/tmp/fusion")
fused_dir = os.path.expanduser("~/PCS/brain/AI/Phoenix/models/fused")
arrays = glob.glob(os.path.join(tmp_dir, "*.npy"))
merged = None
count = 0
for npy in arrays:
    try:
        data = np.load(npy, allow_pickle=True)
        if isinstance(data, dict): data = np.concatenate([v.flatten() for v in data.values()])
        if merged is None:
            merged = data.astype(np.float32)
        else:
            # truncate/pad to smallest common size
            min_len = min(len(merged), len(data))
            merged[:min_len] = (merged[:min_len] + data[:min_len]) / 2
        count += 1
    except Exception as e:
        print("Skipping", npy, ":", e)

if merged is not None:
    out_path = os.path.join(fused_dir, f"pcs_fused_{datetime.datetime.now().strftime('%Y%m%d_%H%M%S')}.npy")
    np.save(out_path, merged)
    print(f"[OK] Fused {count} models into {out_path}")
else:
    print("[WARN] No models fused.")
EOF

# Step 4: Cleanup and report
echo "[CLEANUP] Temporary fusion files retained in $TMP_DIR" | tee -a "$LOG"
echo "=== Fusion Complete $(date) ===" | tee -a "$LOG"

# === BEGIN BODY ===

# === END BODY ===
