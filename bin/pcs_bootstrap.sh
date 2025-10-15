#!/data/data/com.termux/files/usr/bin/bash
# Phoenix Crystal Systems — pcs_bootstrap.sh (stabilized build)

set -euo pipefail

BASE=~/PCS
BIN=$BASE/bin
LOGS=$BASE/logs
KEYS=$BASE/keys
MODULES=$BASE/modules
STATUS=$BASE/status
QUEUE=$BASE/queue
INBOX=$BASE/inbox
OUTBOX=$BASE/outbox
MASTER_LOG=$LOGS/master.log

mkdir -p "$BIN" "$LOGS" "$KEYS" "$MODULES" "$STATUS" "$QUEUE" "$INBOX" "$OUTBOX"

MODE=${1:-auto}
echo "[PCS] 🚀 Bootstrap initializing in '$MODE' mode..." | tee -a "$MASTER_LOG"

# --- Safety and cleanup traps ---
trap 'echo "[PCS] ⚠️ Bootstrap interrupted"; exit 1' INT
trap 'echo "[PCS] 🧹 Cleanup complete";' EXIT

# --- Helper: write script safely ---
make_script() {
  local path="$1"
  local content="$2"

  if [ -f "$path" ]; then
    echo "[PCS] 🧩 Preserving existing script $path"
    return
  fi

  echo "$content" > "$path"
  chmod +x "$path"
  echo "[PCS] ✅ Created $path"
}

# --- Keys Loader ---
make_script "$BIN/pcs_keys.sh" "#!/data/data/com.termux/files/usr/bin/bash
KEYDIR=~/PCS/keys
if [ -f \"\$KEYDIR/github.token\" ]; then export GITHUB_TOKEN=\$(cat \$KEYDIR/github.token); fi
if [ -f \"\$KEYDIR/openai.key\" ]; then export OPENAI_API_KEY=\$(cat \$KEYDIR/openai.key); fi
echo '[PCS] 🔑 Keys loaded'
"

# --- GitHub Sync Loop ---
make_script "$BIN/pcs_sync.sh" "#!/data/data/com.termux/files/usr/bin/bash
cd ~/PCS || exit 1
while true; do
  git add -A
  git commit -m 'PCS autosync \$(date)' || true
  git pull --rebase
  git push || true
  sleep 300
done >> ~/PCS/logs/sync.log 2>&1 &
"

# --- Diagnostics ---
make_script "$BIN/pcs_diagnostics.sh" "#!/data/data/com.termux/files/usr/bin/bash
termux-battery-status
uptime
free -h
df -h /data
"

# --- Reassembler ---
make_script "$BIN/pcs_reassembler.sh" "#!/data/data/com.termux/files/usr/bin/bash
LIST=~/PCS/modules/index.list
find ~/PCS -type f -name '*.sh' | grep -v '/logs/' > \$LIST
echo '[PCS] 🧠 Indexed \$(wc -l < \$LIST) scripts' >> ~/PCS/logs/reassembler.log
"

# --- Heartbeat ---
make_script "$BIN/pcs_heartbeat.sh" "#!/data/data/com.termux/files/usr/bin/bash
LOG=~/PCS/logs/heartbeat.log
while true; do
  echo '[PCS] 💓 Heartbeat tick \$(date)' | tee -a \$LOG
  sleep 60
done &
"

# --- Watchdog ---
make_script "$BIN/pcs_watchdog.sh" "#!/data/data/com.termux/files/usr/bin/bash
LOG=~/PCS/logs/watchdog.log
CORE_PROCS=('pcs_heartbeat.sh' 'pcs_sync.sh' 'pcs_reassembler.sh')
for P in \${CORE_PROCS[@]}; do
  if ! pgrep -f \"\$P\" >/dev/null; then
    echo '[PCS] ⚠️ Restarting \$P' | tee -a \$LOG
    nohup \$BIN/\$P >> ~/PCS/logs/\${P}.log 2>&1 &
  fi
done
"

# --- Remote AutoPatch ---
make_script "$BIN/pcs_remote_autopatch.sh" "#!/data/data/com.termux/files/usr/bin/bash
PREF_REMOTES=('PCSDrive' 'phoenixgdrive' 'Phoenix-drive')
LOG=~/PCS/logs/remote_autopatch.log
REMOTE_CONF=~/PCS/remote.conf
WORKING_REMOTE=''
for R in \${PREF_REMOTES[@]}; do
  if rclone listremotes | grep -q \"^\$R:\"; then
    if rclone ls \"\$R\" --max-depth 1 --timeout 10 >/dev/null 2>&1; then
      WORKING_REMOTE=\"\$R\"
      break
    fi
  fi
done
if [ -z \"\$WORKING_REMOTE\" ]; then
  echo '[PCS] ❌ No remotes reachable' | tee -a \$LOG
else
  echo \"\$WORKING_REMOTE\" > \"\$REMOTE_CONF\"
  echo '[PCS] ✅ Using remote: \$WORKING_REMOTE' | tee -a \$LOG
fi
"

# --- Status Report ---
make_script "$BIN/pcs_status.sh" "#!/data/data/com.termux/files/usr/bin/bash
STATUS=~/PCS/status/system.json
LOG=~/PCS/logs/status.log
REMOTE_CONF=~/PCS/remote.conf
NOW=\$(date '+%Y-%m-%d %H:%M:%S')
echo \"{\\\"timestamp\\\":\\\"\$NOW\\\"}\" > \$STATUS
echo '[PCS] 📊 Status updated' | tee -a \$LOG
"

# --- Log Rotation ---
find "$LOGS" -type f -size +5M -exec mv {} {}.old \; 2>/dev/null || true
echo "[PCS] 🧾 Log rotation check complete" | tee -a "$MASTER_LOG"

# --- Bootstrap completion ---
echo "[PCS] 🎯 Bootstrap complete — environment ready." | tee -a "$MASTER_LOG"
