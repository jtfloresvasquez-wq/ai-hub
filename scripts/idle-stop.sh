#!/usr/bin/env bash
# Billing guard, started by start.sh. Stops the pod when either happens:
#   1. No brain has been loaded in Ollama for IDLE_MIN minutes (default 20), or
#   2. The pod has been up for MAX_HOURS hours (default 3; 0 = no cap).
# Ollama unloads a brain OLLAMA_KEEP_ALIVE (15m) after its last use, so total idle before stop is ~35 min.
set -uo pipefail
IDLE_MIN="${IDLE_MIN:-20}"
MAX_HOURS="${MAX_HOURS:-3}"
DIR="$(cd "$(dirname "$0")" && pwd)"
start=$(date +%s); idle_since=""
while sleep 60; do
  now=$(date +%s)
  if [[ "$MAX_HOURS" -gt 0 && $(( now - start )) -ge $(( MAX_HOURS * 3600 )) ]]; then
    echo "$(date) time cap of ${MAX_HOURS}h reached, stopping"; bash "$DIR/stop.sh"; exit 0
  fi
  loaded=$(OLLAMA_HOST=127.0.0.1:11434 ollama ps 2>/dev/null | tail -n +2 | grep -c . || true)
  # busy if a brain is loaded or a model download is running
  if [[ "${loaded:-0}" -gt 0 ]] || pgrep -f "ollama pull" >/dev/null; then idle_since=""; continue; fi
  [[ -z "$idle_since" ]] && idle_since=$now
  if [[ $(( now - idle_since )) -ge $(( IDLE_MIN * 60 )) ]]; then
    echo "$(date) idle ${IDLE_MIN} min, stopping"; bash "$DIR/stop.sh"; exit 0
  fi
done
