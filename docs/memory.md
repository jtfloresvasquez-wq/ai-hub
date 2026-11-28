# Memory and context

**Straight answer:** it won't be as good as Claude. These are smaller models with shorter working memory. But with the setup below it remembers you between sessions and can look things up in your notes and past chats.

## Two kinds of "remembering"

1. **Context (what it holds in view right now).** Everything in the current chat. When the chat gets longer than the context, the oldest part falls out.
2. **Long-term memory (what it can look up later).** Saved on the network volume, so it survives the pod shutting off:
   - **Chat history:** every chat is saved in Open WebUI's database on `/workspace/open-webui`. You can search old chats from the sidebar, and attach an old chat to a new one with `#`.
   - **Memory facts:** Open WebUI > Settings > Personalization > Memory. Short facts ("I'm studying for Security+") that get added to every chat. Turn it on there.
   - **Context repo:** the [`memory/`](../memory/) folder in this GitHub repo (about you, preferences, projects, people). `scripts/sync-memory.sh` loads it into a Knowledge collection, and the hub searches it on every message (RAG: it pulls only the relevant pieces, so it doesn't eat the context).

## Make every brain read the memory
1. Workspace > Knowledge > + , name it `YupZ0 Memory`. Copy its id from the page address.
2. On the pod: `HUB_API_KEY=<your key> KNOWLEDGE_ID=<id> bash /workspace/ai-hub/scripts/sync-memory.sh`
3. Workspace > Models > each brain (and the IT Help / Cyber Defense presets) > Knowledge > add `YupZ0 Memory`.
4. Re-run step 2 whenever you edit the memory files. Only changed files upload.

## Keeping the context repo in GitHub
- Edit `memory/*.md` on github.com, then on the pod run `git -C /workspace/ai-hub pull` and the sync script.
- Chats themselves stay on the network volume, not GitHub (they're large and private). To keep something from a chat for good, ask the hub to summarize it and paste that into `memory/chats/` or `memory/projects.md`.

## How much each brain holds in view (2x A100 plan)

`start.sh` sets **32K tokens per brain** (roughly 50 pages of text), with a compressed memory cache (`OLLAMA_KV_CACHE_TYPE=q8_0`). That keeps all seven brains loaded at once on 160GB. Ollama's own default on big GPUs is 256K, which wouldn't fit them all.

| Brain | Set in start.sh | Can go higher? |
| --- | --- | --- |
| Mind (Qwen3.8 27B) | 32K | Model supports 256K. Raising it to 64K or 128K in Workspace > Models > Mind > Advanced (num_ctx) should fit on the A100s (my estimate, not tested) |
| Coder, Agent, Cyber Defense, Screen | 32K | Each model's own maximum isn't confirmed; 32K is a safe setting |
| Speed, Cyber Attack (35B) | 32K | Same |

For comparison, Claude works with a much larger context than 32K. The memory search above is what closes most of the gap.

## Limits
- It only knows what's in the chat, the memory facts and the files you synced. It doesn't learn on its own.
- RAG finds pieces by meaning; it can miss things. If it matters, put it in `memory/` plainly.
- The Knowledge "remove old version" step in `sync-memory.sh` uses an endpoint I couldn't confirm. If old versions pile up, delete them in Workspace > Knowledge.
- Nothing here has been tested on a real pod yet.
