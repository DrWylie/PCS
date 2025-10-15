#!/data/data/com.termux/files/usr/bin/bash
# PCS A2A Message Sender

if [ -z "$1" ]; then
  echo "Usage: ./send.sh '{\"source_lang\":\"python\",\"target_lang\":\"shell\",\"message\":\"print(42)\"}'"
  exit 1
fi

DATA="$1"
echo "$DATA" | python3 ~/PCS/core/interconnect/a2a_hub/hub.py
