# YupZ0 AI Hub

A private, web-hosted "Jarvis" hub of several AI brains (most of them abliterated, meaning uncensored) running on a GPU rented by the hour. You open it in your browser like a normal chat site, talk to it by voice or text, and pick which brain you want.

Status (Nov 28, 2026): scripts, docs and a browser extension ready. **Nothing rented, nothing paid, no accounts made yet.**

> **Billing guard is on by default.** `start.sh` stops the pod after about 35 minutes with no use, or after 3 hours, whichever comes first. Run `bash scripts/stop.sh` the moment you're done anyway. Your models and chats stay on the network volume.

## The plan in one line

Rent **2x NVIDIA A100 80GB on RunPod Secure Cloud (~$4.18/hr)**, a couple of hours at a time, so every brain stays loaded at once. Keep the models on a **150GB network volume (~$10.50/month)**, run **Ollama** (serves the brains) + **Open WebUI** (the website, logins, voice), and shut the pod down when you're done.

## What it costs

Prices read from [RunPod's pricing page](https://www.runpod.io/pricing) on Nov 28, 2026. They change, so check before renting.

| Item | Price | Notes |
| --- | --- | --- |
| **2x A100 80GB PCIe, Secure Cloud (the plan)** | **$4.18/hr** ($2.09 each) | 160GB total: all brains loaded together |
| 2x A100 80GB SXM, Secure Cloud | $4.38/hr ($2.19 each) | Slightly faster; not needed for this |
| 2x A100 80GB, Community Cloud | from $2.38/hr | Cheaper, but hosts vary and may be less reliable |
| A40 48GB (cheap backup plan) | $0.59/hr | Brains swap in and out; see below |
| RTX 3090 24GB (budget) | $0.50/hr | One big brain at a time |
| RTX 4090 24GB | $0.89/hr | Same models as 3090, ~1.5x faster |
| Network volume, 150GB | ~$10.50/month | $0.07/GB/month; all brains are ~118GB |
| 2-hour session on 2x A100 | ~$8.36 | + storage |
| 4 hours a day for 30 days | ~$502/month | + storage; you only pay for hours the pod is on |

No other rentals are needed. Models download free from Hugging Face. RunPod bills per second.

## The brains (models)

All picks were checked on their Hugging Face pages on Nov 28, 2026. **ABLITERATED** = refusal behavior removed. These are less safe and can be slightly less accurate than the originals; their makers say to use them in controlled settings only.

| Role | Model | Type | File / size | Why this one |
| --- | --- | --- | --- | --- |
| Mind (Jarvis: chat, reasoning, vision) | [Huihui-Qwen3.8-27B-abliterated-GGUF](https://huggingface.co/huihui-ai/Huihui-Qwen3.8-27B-abliterated-GGUF) | ABLITERATED | `UD-Q4_K_XL`, 17.4GB | Top-rated open model that fits one GPU in late 2026; sees images; 256K context |
| Coder | [Huihui-Qwen3.8-27B-Coder390-EfficientThink-abliterated-GGUF](https://huggingface.co/huihui-ai/Huihui-Qwen3.8-27B-Coder390-EfficientThink-abliterated-GGUF) | ABLITERATED | `IQ3_S`, 12.1GB | Coding-tuned Qwen3.8 27B; only quant confirmed on the page is IQ3_S |
| Agent (tools, web browsing) | [Muse-Glimmer-30B-Abliterated-GGUF](https://huggingface.co/Blackfrost-Research/Muse-Glimmer-30B-Abliterated-GGUF) | ABLITERATED | `Q4_K_M`, ~16.9GB | Base model built to recover from failed tool calls; 0/300 refusals on its test |
| Speed (fast worker) | [Huihui-Qwen3.6-35B-A3B-abliterated-MTP-GGUF](https://huggingface.co/huihui-ai/Huihui-Qwen3.6-35B-A3B-abliterated-MTP-GGUF) | ABLITERATED | `Q6_K`, 29.2GB | Mixture-of-experts: only 3B active, so very fast (~120 tok/s base on a 4090) |
| Cyber Attack (authorized testing only) | [Huihui-CyberStrike-OffSec-35B-abliterated-GGUF](https://huggingface.co/huihui-ai/Huihui-CyberStrike-OffSec-35B-abliterated-GGUF) | ABLITERATED | `Q6_K`, 29.2GB | Pentest-tuned; use only on in-scope bug bounty targets |
| Cyber Defense (blue team) | [Dolphin3-Cyber-8B-GGUF](https://huggingface.co/RavichandranJ/Dolphin3-Cyber-8B-GGUF) | ABLITERATED | `Q6_K`, 6.6GB | Card lists hardening, SIEM rules, IDS signatures, threat hunting, incident response, NIST/ISO. Small, so it loads next to the Mind |
| IT Help (all IT issues) | Same Mind model with the "IT Help" preset | ABLITERATED | no extra download | No dedicated abliterated IT model beat the Mind; the preset in `presets/` gives it a help-desk role |
| Screen (sees and clicks screens) | [UI-TARS-1.5-7B-GGUF](https://huggingface.co/Mungert/UI-TARS-1.5-7B-GGUF) | normal (no abliterated version found) | `Q6_K`, 6.25GB | ByteDance's open GUI agent model; Agent S recommends it for clicking accuracy |
| Ears + Voice (live voice chat) | Whisper (built in) + [Kokoro-FastAPI](https://github.com/remsky/Kokoro-FastAPI) | normal | ~1-2GB total | Talk to it like a call: Open WebUI's call button, Whisper hears you, Kokoro talks back |

On 2x A100 (160GB): all seven brains (~118GB) plus voice and 32K of context each fit at once, so nothing swaps. `scripts/preload.sh` loads them all right after start. Ollama spreads them across both GPUs by itself.

Why Defense is a separate model: the Cyber Attack model is tuned for offense. Dolphin3-Cyber's card lists blue-team training. It's built on an older 8B base, so for hard defense questions ask the Mind too.

Cheaper backup plan: one A40 48GB ($0.59/hr) runs the same repo. Set `GPU_PLAN=a40` before `start.sh`; then only the Mind plus one small brain stay loaded and the rest swap in. A 24GB card (3090/4090) can run the Mind, Coder and Agent one at a time.

## Memory

The hub remembers you through memory files plus search over them and your past chats. See [docs/memory.md](docs/memory.md) for how it works and how much each brain can hold in view.

## Extra tools

- **Live voice chat:** [docs/voice.md](docs/voice.md). Run `scripts/start-voice.sh`, then press the call button in a chat.
- **Computer use (see and click screens):** [docs/computer-use.md](docs/computer-use.md). Controlling your own PC needs a small app on your PC (Agent S); the pod can't reach your screen by itself.
- **Browser extension:** [extension/](extension/) and [docs/browser-extension.md](docs/browser-extension.md). Load it unpacked in Chrome; it reads the page and, after you press Run, clicks and types on it.

Not included yet (phase 2): image (Z-Image-Turbo / Qwen-Image), video (Wan 2.2 5B), the LangGraph "Jarvis" supervisor. See [docs/roadmap.md](docs/roadmap.md).

## Setup steps

Steps marked **YOUR YES** need you to click or approve. Claude can do the rest from your Chrome and the pod's web terminal.

1. **YOUR YES:** make a RunPod account (accepting terms).
2. **YOUR YES:** add credit, e.g. $10 (payment).
3. **YOUR YES:** create a 150GB network volume in a Secure Cloud data center that has A100 80GB (~$10.50/month ongoing).
4. **YOUR YES:** deploy a pod: GPU = A100 80GB PCIe, GPU count = 2, Secure Cloud, template = RunPod PyTorch (any CUDA 12 image), attach the network volume at `/workspace`, expose HTTP port `8080`. Billing starts here.
5. In the pod's web terminal, run:
   ```bash
   cd /workspace && git clone <this repo> ai-hub   # or upload the scripts folder
   bash ai-hub/scripts/start.sh
   ```
6. Pull the brains (one time; they stay on the volume), then load them all:
   ```bash
   bash /workspace/ai-hub/scripts/pull-models.sh --all
   bash /workspace/ai-hub/scripts/preload.sh
   ```
7. Open the pod's port 8080 link right away and **create your admin account first** with a strong password. The link is public. Then in Admin > Settings, turn off new sign-ups.
8. Voice: `bash /workspace/ai-hub/scripts/start-voice.sh`, then set Admin > Settings > Audio as in [docs/voice.md](docs/voice.md). In a chat, press the call button and talk.
9. Presets: in Workspace > Models, create "IT Help" and "Cyber Defense" using the prompts in [presets/](presets/).
10. When done for the day:
   ```bash
   bash /workspace/ai-hub/scripts/stop.sh
   ```
   The billing guard also stops it after ~35 min idle or 3 hours. Change the cap with `bash scripts/start.sh 5` (5 hours).

Details: [docs/setup.md](docs/setup.md) · Security: [docs/security.md](docs/security.md) · Costs: [docs/costs.md](docs/costs.md)

## Honest limits

- Models don't upgrade or learn on their own. New info comes from memory/knowledge bases; better models come from swapping in new versions.
- Abliterated models stop refusing; they don't get smarter. Keep a normal model for accuracy-critical study work.
- Not yet tested on a real pod. Expect small fixes on first run.

## Research

Full research doc (costs, model lineup, hub design): https://claude.ai/artifact/SfxhAYyWJFSLkajLpXfXoU
