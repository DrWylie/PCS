#!/data/data/com.termux/files/usr/bin/python
import os, hashlib, datetime

fusion_dir = os.path.expanduser("~/PCS/tmp/fusion")
log_path = os.path.expanduser("~/PCS/logs/fusion_diagnostics.log")

def sha256sum(filename):
    h = hashlib.sha256()
    with open(filename, "rb") as f:
        for chunk in iter(lambda: f.read(8192), b""):
            h.update(chunk)
    return h.hexdigest()

with open(log_path, "a") as log:
    log.write(f"=== PCS Fusion Diagnostic {datetime.datetime.now()} ===\n")
    log.write(f"Analyzing fusion output in: {fusion_dir}\n\n")
    total_size = 0
    for root, _, files in os.walk(fusion_dir):
        for file in files:
            path = os.path.join(root, file)
            size = os.path.getsize(path)
            total_size += size
            log.write(f"{size/1024/1024:.2f} MB\t{path}\n")
            try:
                log.write(f"SHA256: {sha256sum(path)}\n")
            except Exception as e:
                log.write(f"Error hashing {path}: {e}\n")
    log.write(f"\nTotal size: {total_size/1024/1024:.2f} MB\n")
    log.write("=== Fusion diagnostic complete ===\n\n")

print(f"Fusion diagnostics complete. Log saved to {log_path}")

# === BEGIN BODY ===

# === END BODY ===
