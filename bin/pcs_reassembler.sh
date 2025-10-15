#!/data/data/com.termux/files/usr/bin/bash
LIST=~/PCS/modules/index.list
find ~/PCS -type f -name '*.sh' | grep -v '/logs/' > $LIST
echo '[PCS] 🧠 Indexed $(wc -l < $LIST) scripts' >> ~/PCS/logs/reassembler.log

