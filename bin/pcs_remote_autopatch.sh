#!/data/data/com.termux/files/usr/bin/bash
PREF_REMOTES=('PCSDrive' 'phoenixgdrive' 'Phoenix-drive')
LOG=~/PCS/logs/remote_autopatch.log
REMOTE_CONF=~/PCS/remote.conf
WORKING_REMOTE=''
for R in ${PREF_REMOTES[@]}; do
  if rclone listremotes | grep -q "^$R:"; then
    if rclone ls "$R" --max-depth 1 --timeout 10 >/dev/null 2>&1; then
      WORKING_REMOTE="$R"
      break
    fi
  fi
done
if [ -z "$WORKING_REMOTE" ]; then
  echo '[PCS] ❌ No remotes reachable' | tee -a $LOG
else
  echo "$WORKING_REMOTE" > "$REMOTE_CONF"
  echo '[PCS] ✅ Using remote: $WORKING_REMOTE' | tee -a $LOG
fi

