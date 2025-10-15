#!/data/data/com.termux/files/usr/bin/bash
STATUS=~/PCS/status/system.json
LOG=~/PCS/logs/status.log
REMOTE_CONF=~/PCS/remote.conf
NOW=$(date '+%Y-%m-%d %H:%M:%S')
echo "{\"timestamp\":\"$NOW\"}" > $STATUS
echo '[PCS] 📊 Status updated' | tee -a $LOG

