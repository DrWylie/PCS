#!/data/data/com.termux/files/usr/bin/bash
KEYDIR=~/PCS/keys
if [ -f "$KEYDIR/github.token" ]; then export GITHUB_TOKEN=$(cat $KEYDIR/github.token); fi
if [ -f "$KEYDIR/openai.key" ]; then export OPENAI_API_KEY=$(cat $KEYDIR/openai.key); fi
echo '[PCS] 🔑 Keys loaded'

