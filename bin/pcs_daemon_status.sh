#!/data/data/com.termux/files/usr/bin/bash
INGEST_PID=$(pgrep -f pcs_ingestd.sh)
SYNTH_PID=$(pgrep -f pcs_synthesisd.sh)

echo "=== PCS Daemon Status ==="
if [ -n "$INGEST_PID" ]; then
  echo "📥 IngestD  : 🟢 Online (PID $INGEST_PID)"
else
  echo "📥 IngestD  : 🔴 Offline"
fi

if [ -n "$SYNTH_PID" ]; then
  echo "🧬 SynthesisD : 🟢 Online (PID $SYNTH_PID)"
else
  echo "🧬 SynthesisD : 🔴 Offline"
fi
