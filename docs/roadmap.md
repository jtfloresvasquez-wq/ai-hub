# Roadmap

## Phase 1 (this repo): chat + voice hub
Ollama + Open WebUI, five brains, Whisper voice input.

## Phase 2: Jarvis and specialists
- Kokoro TTS for natural voice replies (Open WebUI Admin > Audio > OpenAI-compatible, pointing at a Kokoro-FastAPI server).
- LangGraph supervisor: Mind routes each request to Coder, Agent, Speed or Cyber; supervisors can manage sub-supervisors (sub-agents).
- Browser-Use for web browsing with a local model.
- ComfyUI for images (Z-Image-Turbo, Qwen-Image) and video (Wan 2.2 TI2V-5B).

## Phase 3: "growth"
- Memory + knowledge bases (new info without retraining).
- Agents that edit their own prompts/tools inside a git-tracked sandbox, with your approval before changes go live.
- Optional LoRA fine-tune with Unsloth on a rented GPU (cost unconfirmed; time a short test first).
- Weekly check of Hugging Face for newer abliterated versions; you choose when to swap.
