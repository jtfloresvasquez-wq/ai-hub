#!/usr/bin/env bash
# Start Kokoro text-to-speech so the hub can talk back (live voice chat).
# Runs on the pod at 127.0.0.1:8880. Open WebUI reaches it inside the pod; nothing new is exposed.
set -euo pipefail
WS=/workspace
mkdir -p "$WS/logs"
export PATH="$HOME/.local/bin:$PATH"
command -v uv >/dev/null || curl -LsSf https://astral.sh/uv/install.sh | sh

# espeak-ng is an optional fallback for unknown words (per Kokoro-FastAPI's README)
command -v espeak-ng >/dev/null || (apt-get update -qq && apt-get install -y -qq espeak-ng) || true

if [[ ! -d "$WS/Kokoro-FastAPI" ]]; then
  git clone https://github.com/remsky/Kokoro-FastAPI.git "$WS/Kokoro-FastAPI"
fi
cd "$WS/Kokoro-FastAPI"
if ! curl -fs http://127.0.0.1:8880/health >/dev/null 2>&1; then
  nohup ./start-gpu.sh > "$WS/logs/kokoro.log" 2>&1 &
  echo "Kokoro starting (first run downloads the voice model). Log: $WS/logs/kokoro.log"
  for i in $(seq 1 60); do
    curl -fs http://127.0.0.1:8880/health >/dev/null 2>&1 && { echo "Kokoro is up on 127.0.0.1:8880"; break; }
    sleep 5
  done
else
  echo "Kokoro already running."
fi
echo "Open WebUI: Admin > Settings > Audio > Text-to-Speech = OpenAI, URL http://127.0.0.1:8880/v1, key: not-needed, model: kokoro, voice: af_bella"
