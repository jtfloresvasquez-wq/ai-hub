# Live voice chat

Talk to the hub like a phone call. Everything runs on the rented GPU.

- **Ears:** Whisper speech-to-text, built into Open WebUI. `start.sh` sets `WHISPER_MODEL=small` (more accurate than the default `base`).
- **Voice:** [Kokoro-FastAPI](https://github.com/remsky/Kokoro-FastAPI), an open-source text-to-speech server with an OpenAI-compatible API, run on the GPU.
- **Call mode:** Open WebUI's call (headphones) button in a chat keeps listening, sends what you say, and reads the answer aloud.

## Setup (each session)
1. `bash /workspace/ai-hub/scripts/start-voice.sh`
2. First time only, in Open WebUI > Admin Panel > Settings > Audio:
   - Speech-to-Text engine: Whisper (local)
   - Text-to-Speech engine: OpenAI
   - API base URL: `http://127.0.0.1:8880/v1`
   - API key: `not-needed` (anything works)
   - TTS model: `kokoro`, voice: `af_bella` (try others at `/web` on the Kokoro server)
3. Open a chat, pick the Mind (fastest replies) and press the call button. Allow the microphone in your browser.

Settings come from [Open WebUI's Kokoro guide](https://docs.openwebui.com/features/audio/text-to-speech/Kokoro-FastAPI-integration).

## Notes
- Latency comes mostly from the brain's answer. The Mind or Speed models feel most like a live call; the 29GB models are slower to start.
- The RunPod proxy cuts any request at 100 seconds, so keep voice turns short.
- Not tested on a real pod yet. Kokoro's README shows `./start-gpu.sh` without Docker but doesn't name a CUDA version.
