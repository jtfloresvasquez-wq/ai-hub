#!/usr/bin/env bash
# Download the brains from Hugging Face into the network volume (one time).
# ABLITERATED models: refusal behavior removed. Use responsibly.
set -euo pipefail
export OLLAMA_MODELS=/workspace/ollama/models
export OLLAMA_HOST=127.0.0.1:11434

CORE=(
  "hf.co/huihui-ai/Huihui-Qwen3.8-27B-abliterated-GGUF:UD-Q4_K_XL"                  # Mind  17.4GB
  "hf.co/huihui-ai/Huihui-Qwen3.8-27B-Coder390-EfficientThink-abliterated-GGUF:IQ3_S" # Coder 12.1GB
  "hf.co/Blackfrost-Research/Muse-Glimmer-30B-Abliterated-GGUF:Q4_K_M"              # Agent ~16.9GB
)
BIG=(  # 29.2GB each: need a 48GB card
  "hf.co/huihui-ai/Huihui-Qwen3.6-35B-A3B-abliterated-MTP-GGUF:Q6_K"                # Speed
  "hf.co/huihui-ai/Huihui-CyberStrike-OffSec-35B-abliterated-GGUF:Q6_K"             # Cyber
)

for m in "${CORE[@]}"; do echo ">> $m"; ollama pull "$m" || echo "!! failed: $m"; done
if [[ "${1:-}" == "--all" ]]; then
  for m in "${BIG[@]}"; do echo ">> $m"; ollama pull "$m" || echo "!! failed: $m"; done
fi
ollama list
