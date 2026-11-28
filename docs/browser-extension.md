# Hub browser extension (Chrome)

A small Chrome extension in [`extension/`](../extension/) that connects Chrome to your hub.

- **Ask:** chat with any hub brain from a side panel.
- **Use this page:** sends the page's text and a numbered list of its buttons, links and boxes along with your question.
- **Act:** the brain proposes steps (click item 4, type into item 7, scroll). You see them and press **Run** before anything happens. Nothing runs on its own.

## Install (you do this, about 1 minute)
1. Chrome > `chrome://extensions` > turn on **Developer mode** (top right).
2. **Load unpacked** > pick the `extension` folder from this repo (download the repo as a zip from GitHub and unzip it first).
3. Pin "YupZ0 Hub", click it to open the side panel.
4. Open the settings in the panel and paste:
   - Hub URL: `https://<pod-id>-8080.proxy.runpod.net`
   - API key: from Open WebUI > Settings > Account > API keys
   - Model: the brain to use (the Agent model is built for tool steps)

## Limits
- Works on normal web pages, not on `chrome://` pages or the Chrome Web Store.
- It sees only the open tab, and only when you press a button.
- The hub link changes when you make a new pod; update it in settings.
- Not tested against a real hub yet.

## Bigger option
[Nanobrowser](https://github.com/nanobrowser/nanobrowser) is a more capable open-source Chrome agent that can do long multi-step tasks. Its README says it supports custom OpenAI-compatible providers, so it can point at the same hub URL + `/api` and API key.
