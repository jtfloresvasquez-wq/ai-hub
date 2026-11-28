# Hub memory ("context repo")

These files are what every brain reads about you. Keep them short and true. The hub searches them on every chat (RAG), so you don't have to repeat yourself.

- `about-me.md`: who you are, goals
- `preferences.md`: how you want answers
- `projects.md`: what you're working on and where each one stands
- `people.md`: people who come up, and how you know them
- `chats/`: optional notes or summaries you want kept (not the raw chat database)

Edit them on GitHub or on the pod, then run `bash scripts/sync-memory.sh` to load them into the hub. See [../docs/memory.md](../docs/memory.md).
