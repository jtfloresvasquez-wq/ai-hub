#!/usr/bin/env bash
# Start the hub on a RunPod pod. Usage: bash start.sh [hours_until_auto_stop]
# Everything lives on /workspace (the network volume) so it survives the pod being deleted.
set -euo pipefail

WS=/workspace
export OLLAMA_MODELS="$WS/ollama/models"   # models stay on the volume
export OLLAMA_HOST=127.0.0.1:11434          # Ollama only reachable inside the pod
export OLLAMA_KEEP_ALIVE=30m                # keep brains loaded 30 min after last use
export OLLAMA_MAX_LOADED_MODELS=2           # two brains at once on a 48GB card
export DATA_DIR="$WS/open-webui"            # chats, users, memory
export OLLAMA_BASE_URL=http://127.0.0.1:11434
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

# 3. Optional auto-stop so a forgotten pod doesn't keep billing
if [[ "${1:-}" =~ ^[0-9]+$ ]]; then
  nohup bash -c "sleep $(( $1 * 3600 )); runpodctl pod stop \$RUNPOD_POD_ID" > "$WS/logs/autostop.log" 2>&1 &
  echo "Auto-stop set for $1 hour(s)."
fi

echo "Hub starting. Open WebUI takes a minute on first run. Logs: $WS/logs"
echo "Open this pod's port 8080 link from the RunPod console, and create your admin account first."
