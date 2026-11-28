# Setup details

## Pod settings (RunPod)
- GPU: A40 48GB (or RTX 3090/4090 24GB on a budget)
- Template: RunPod PyTorch, CUDA 12 (Ollama brings its own CUDA runtime)
- Network volume: 100GB, mounted at `/workspace`
- Exposed HTTP port: 8080 (Open WebUI). Do NOT expose 11434 (Ollama has no login).
- Container disk: 20GB is plenty (models live on the volume)

## Every session
1. Deploy a pod with the volume attached (or start the stopped one).
2. Web terminal: `bash /workspace/ai-hub/scripts/start.sh` (billing guard: stops after ~35 min idle or 3 hours; `start.sh 5` for a 5-hour cap).
3. Open the port 8080 link. Log in.
4. Finish: `bash /workspace/ai-hub/scripts/stop.sh` (GPU billing stops; volume keeps everything). If RunPod won't stop a pod with a network volume, the script deletes it instead, which keeps the volume.

## First session only
- `bash /workspace/ai-hub/scripts/pull-models.sh` (add `--all` on a 48GB card for Speed + Cyber).
- Create the admin account immediately, then disable sign-ups in Admin > Settings.
- Admin > Settings > Audio: speech-to-text = Whisper (local).
- In Workspace > Models, give each brain a name and a system prompt (Mind, Coder, Agent, Speed, Cyber Attack, Cyber Defense, Screen). Make IT Help from the Mind model with `presets/it-help.md`.
- Voice: `bash /workspace/ai-hub/scripts/start-voice.sh` each session (see docs/voice.md).
- For the browser extension and Agent S: Settings > Account > API keys in Open WebUI. If no API key option shows, an admin setting may need to be turned on first (not confirmed).

## Logs
`/workspace/logs/ollama.log`, `/workspace/logs/open-webui.log`

## Unconfirmed (check on first run)
- That `ollama pull hf.co/...` accepts each quant tag listed (tags come from each model page).
- The Muse-Glimmer page's own commands name a `The-freezer/...` repo while its URL is `Blackfrost-Research/...`. If the pull fails, try the other name.
- That `runpodctl` is present in the pod image (RunPod's docs show it used inside pods).
- Open WebUI first start downloads a lot; give it a few minutes.
- That Ollama loads vision for UI-TARS from a `hf.co/` pull. Its page only shows llama.cpp with a separate mmproj file. If screenshots don't work, see docs/computer-use.md.
- Kokoro-FastAPI's `start-gpu.sh` without Docker: its README shows it but doesn't name a CUDA version.
- Whether RunPod lets you stop (not only terminate) a pod that has a network volume. Forum posts say terminate only; RunPod's docs show Stop. `stop.sh` handles both.
- That `ollama pull` matches the lowercase `q6_k` file names in the UI-TARS repo to the `Q6_K` tag.
