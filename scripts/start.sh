#!/usr/bin/env bash
# Start the hub on a RunPod pod. Usage: bash start.sh [max_hours]
# Billing guard is ON by default: stops the pod after ~35 min idle or 3 hours, whichever comes first.
# bash start.sh 5 = 5-hour cap. bash start.sh 0 = no time cap (idle stop still on).
# Everything lives on /workspace (the network volume) so it survives the pod being deleted.
set -euo pipefail

WS=/workspace
export OLLAMA_MODELS="$WS/ollama/models"   # models stay on the volume
export OLLAMA_HOST=127.0.0.1:11434          # Ollama only reachable inside the pod
export OLLAMA_KEEP_ALIVE=15m                # unload a brain 15 min after last use
export OLLAMA_MAX_LOADED_MODELS=2           # Mind + one small brain on a 48GB card (voice runs outside Ollama)
export DATA_DIR="$WS/open-webui"            # chats, users, memory
export OLLAMA_BASE_URL=http://127.0.0.1:11434
export WHISPER_MODEL=small                  # speech-to-text model for voice chat (default is base)
mkdir -p "$OLLAMA_MODELS" "$DATA_DIR" "$WS/logs"

# 1. Ollama (no systemd in RunPod containers, so run it directly)
if ! command -v ollama >/dev/null; then
  curl -fsSL https://ollama.com/install.sh | sh
fi
if ! pgrep -x ollama >/dev/null; then
  nohup ollama serve > "$WS/logs/ollama.log" 2>&1 &
  sleep 5
fi

# 2. Open WebUI via uv (per Open WebUI's quick start), on port 8080
if ! command -v uv >/dev/null; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
fi
if ! pgrep -f "open-webui" >/dev/null; then
  nohup uvx --python 3.11 open-webui@latest serve --host 0.0.0.0 --port 8080 \
    > "$WS/logs/open-webui.log" 2>&1 &
fi

# 3. Billing guard (idle + time cap). See scripts/idle-stop.sh
DIR="$(cd "$(dirname "$0")" && pwd)"
if ! pgrep -f idle-stop.sh >/dev/null; then
  MAX_HOURS="${1:-3}" nohup bash "$DIR/idle-stop.sh" > "$WS/logs/idle-stop.log" 2>&1 &
  echo "Billing guard on: stops after ~35 min idle or ${1:-3} hour(s)."
fi

echo "Hub starting. Open WebUI takes a minute on first run. Logs: $WS/logs"
echo "Open this pod's port 8080 link from the RunPod console, and create your admin account first."
