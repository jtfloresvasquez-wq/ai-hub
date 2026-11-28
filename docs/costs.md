# Costs (A100 prices read Nov 28, 2026; others Nov 25; prices change)

| Provider | GPU | $/hr | Notes |
| --- | --- | --- | --- |
| RunPod | RTX 3090 24GB | 0.50 | per-second billing |
| RunPod | RTX 4090 24GB | 0.89 | |
| RunPod | A40 48GB | 0.59 | cheap backup plan |
| RunPod | RTX A6000 48GB | 0.69 | |
| RunPod | A100 80GB PCIe | 2.09 secure / from 1.19 community | **the plan: 2 of these = $4.18/hr** |
| RunPod | A100 80GB SXM | 2.19 secure / from 1.39 community | |
| RunPod | H100 80GB PCIe | 2.89 secure / from 1.99 community | |
| Vast.ai | RTX 4090 | ~0.30 to 0.48 | varies by host; storage bills even when stopped |
| Hugging Face Endpoints | L4 / L40S / A100 | 0.80 / 1.80 / 2.50 | one model per endpoint, so pricier for a hub |

Storage on RunPod: network volume $0.07/GB/month (100GB = ~$7). Pod volume disk $0.10/GB/month running, $0.20 stopped.

Disk: all brains ~118GB, so use a 150GB volume (~$10.50/month). It bills every month even when no pod runs.

Examples on 2x A100 Secure: 1 hour = $4.18. 2-hour session = $8.36. 4 hours a day for 30 days = ~$502, plus storage. RunPod bills by the second and only while the pod is on.

On the A40 backup plan: 2-hour session = ~$1.18.

Sources: https://www.runpod.io/pricing · https://docs.vast.ai/instances/storage · https://huggingface.co/docs/inference-endpoints/pricing
