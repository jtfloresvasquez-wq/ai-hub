#!/usr/bin/env bash
# Load every pulled brain into GPU memory so the first answer from each is instant (2x A100 plan).
# Brains unload 15 min after their last use (OLLAMA_KEEP_ALIVE), which lets the billing guard stop an idle pod.
set -uo pipefail
export OLLAMA_HOST=127.0.0.1:11434
for m in $(ollama list | tail -n +2 | awk '{print $1}'); do
  echo ">> loading $m"
  curl -s http://127.0.0.1:11434/api/generate -d "{\"model\":\"$m\",\"keep_alive\":\"15m\"}" >/dev/null || echo "!! failed: $m"
done
ollama ps
