# Costs (read Nov 25, 2026; prices change)

| Provider | GPU | $/hr | Notes |
| --- | --- | --- | --- |
| RunPod | RTX 3090 24GB | 0.50 | per-second billing |
| RunPod | RTX 4090 24GB | 0.89 | |
| RunPod | A40 48GB | 0.59 | recommended |
| RunPod | RTX A6000 48GB | 0.69 | |
| RunPod | A100 80GB | 1.19 community / 2.09 secure | |
| Vast.ai | RTX 4090 | ~0.30 to 0.48 | varies by host; storage bills even when stopped |
| Hugging Face Endpoints | L4 / L40S / A100 | 0.80 / 1.80 / 2.50 | one model per endpoint, so pricier for a hub |

Storage on RunPod: network volume $0.07/GB/month (100GB = ~$7). Pod volume disk $0.10/GB/month running, $0.20 stopped.

Example: 5-hour A40 session = $2.95. $20/month = ~22 A40 hours after storage.

Sources: https://www.runpod.io/pricing · https://docs.vast.ai/instances/storage · https://huggingface.co/docs/inference-endpoints/pricing
