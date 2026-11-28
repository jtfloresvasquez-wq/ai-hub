#!/usr/bin/env bash
# Stop billing for the GPU. With a network volume, your models and chats stay saved on /workspace.
# Default 'stop' tries to stop the pod and, if RunPod refuses (pods with a network volume may only allow
# terminate), deletes it instead. 'delete' always removes it. The network volume is kept either way.
set -uo pipefail
MODE="${1:-stop}"
if [[ "$MODE" != "delete" ]] && runpodctl pod stop "$RUNPOD_POD_ID"; then
  echo "Pod stopped."
else
  runpodctl pod delete "$RUNPOD_POD_ID" && echo "Pod deleted. Network volume kept."
fi
