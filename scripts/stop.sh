#!/usr/bin/env bash
# Stop billing for the GPU. With a network volume, your models and chats stay saved.
# 'stop' keeps the pod (small disk fee while stopped); 'delete' removes it entirely (volume still kept).
set -euo pipefail
MODE="${1:-stop}"
if [[ "$MODE" == "delete" ]]; then
  runpodctl pod delete "$RUNPOD_POD_ID"
else
  runpodctl pod stop "$RUNPOD_POD_ID"
fi
