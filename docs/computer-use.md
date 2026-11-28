# Computer use (see the screen, click and type)

## How it works
- **Brain that plans:** the Mind model on the hub.
- **Eyes that find buttons:** UI-TARS-1.5-7B ("Screen"), ByteDance's open GUI agent model, pulled by `pull-models.sh`. No abliterated version exists that I could find.
- **Hands:** [Agent S](https://github.com/simular-ai/Agent-S) (`pip install gui-agents`), an open-source app that takes screenshots, asks the models what to do, and moves the mouse and keyboard.

**The important part:** the hub runs on a rented server, so it can't touch your PC's screen by itself. To control your own PC, Agent S runs on your PC and talks to the hub over the internet. Without it, the pod could only control a virtual desktop inside the pod.

## Setup on your PC (untested)
1. Install Python 3.11+, then: `pip install gui-agents`
2. Agent S uses Tesseract for reading text on screen. On Windows, install it from the Tesseract project and add it to PATH.
3. In Open WebUI, make an API key: Settings > Account > API keys.
4. Run (replace the pod link and key):
   ```bash
   agent_s \
     --provider openai \
     --model <Mind model name as shown in Open WebUI> \
     --model_url https://<pod-id>-8080.proxy.runpod.net/api \
     --model_api_key <your Open WebUI API key> \
     --ground_provider openai \
     --ground_url https://<pod-id>-8080.proxy.runpod.net/api \
     --ground_api_key <your Open WebUI API key> \
     --ground_model <UI-TARS model name as shown in Open WebUI> \
     --grounding_width 1920 --grounding_height 1080
   ```
   The 1920x1080 values are what Agent S's README gives for UI-TARS-1.5-7B. Its README example uses `--ground_provider huggingface`; using `openai` against Open WebUI is my guess and not confirmed.

## Safety
- Agent S can run code on your PC if you add `--enable_local_env`. Leave that off.
- It acts with your user's permissions. Watch it, keep a hand on the mouse, and don't leave it running on banking or account pages.
- Its README says it's built for one monitor.

## If screenshots don't work
UI-TARS's GGUF page only shows llama.cpp with a separate vision file (mmproj). If Ollama's pull doesn't see images, run UI-TARS with `llama-server --mmproj` on the pod instead. That's a phase 2 fix.
