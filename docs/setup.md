# Setup details

## Pod settings (RunPod)
- GPU: A40 48GB (or RTX 3090/4090 24GB on a budget)
- Template: RunPod PyTorch, CUDA 12 (Ollama brings its own CUDA runtime)
- Network volume: 100GB, mounted at `/workspace`
- Exposed HTTP port: 8080 (Open WebUI). Do NOT expose 11434 (Ollama has no login).
- Container disk: 20GB is plenty (models live on the volume)

## Every session
1. Deploy a pod with the volume attached (or start the stopped one).
2. Web terminal: `bash /workspace/ai-hub/scripts/start.sh 5` (5 = auto-stop after 5 hours).
3. Open the port 8080 link. Log in.
4. Finish: `bash /workspace/ai-hub/scripts/stop.sh delete` (GPU billing stops; volume keeps everything).

## First session only
- `bash /workspace/ai-hub/scripts/pull-models.sh` (add `--all` on a 48GB card for Speed + Cyber).
- Create the admin account immediately, then disable sign-ups in Admin > Settings.
- Admin > Settings > Audio: speech-to-text = Whisper (local).
- In Workspace > Models, give each brain a name and a system prompt (Mind, Coder, Agent, Speed, Cyber).

## Logs
`/workspace/logs/ollama.log`, `/workspace/logs/open-webui.log`

## Unconfirmed (check on first run)
- That `ollama pull hf.co/...` accepts each quant tag listed (tags come from each model page).
- The Muse-Glimmer page's own commands name a `The-freezer/...` repo while its URL is `Blackfrost-Research/...`. If the pull fails, try the other name.
- That `runpodctl` is present in the pod image (RunPod's docs show it used inside pods).
- Open WebUI first start downloads a lot; give it a few minutes.
