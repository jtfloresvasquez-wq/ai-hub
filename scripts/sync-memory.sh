#!/usr/bin/env bash
# Load memory/*.md (and memory/chats/*.md) into an Open WebUI Knowledge collection so every brain can search them.
# One-time: in Open WebUI, Workspace > Knowledge > + , name it "YupZ0 Memory", copy its id from the page URL.
# Usage: HUB_API_KEY=... KNOWLEDGE_ID=... bash scripts/sync-memory.sh
# Only files that changed since the last sync are re-uploaded.
set -euo pipefail
HUB="${HUB:-http://127.0.0.1:8080}"
: "${HUB_API_KEY:?Set HUB_API_KEY (Open WebUI > Settings > Account > API keys)}"
: "${KNOWLEDGE_ID:?Set KNOWLEDGE_ID (from the Knowledge collection page URL)}"
DIR="$(cd "$(dirname "$0")/.." && pwd)"
STATE=/workspace/open-webui/memory-sync.tsv   # name<TAB>sha<TAB>file_id, kept on the volume
mkdir -p "$(dirname "$STATE")"; touch "$STATE"
AUTH=(-H "Authorization: Bearer $HUB_API_KEY")

shopt -s nullglob
for f in "$DIR"/memory/*.md "$DIR"/memory/chats/*.md; do
  name="${f#$DIR/}"
  [[ "$(basename "$f")" == "README.md" ]] && continue
  sha=$(sha256sum "$f" | cut -d' ' -f1)
  old=$(awk -F'\t' -v n="$name" '$1==n' "$STATE" || true)
  [[ -n "$old" && "$(cut -f2 <<<"$old")" == "$sha" ]] && { echo "unchanged  $name"; continue; }
  if [[ -n "$old" ]]; then   # remove the old version from the collection (endpoint not confirmed; failure is ignored)
    curl -fs -X POST "${AUTH[@]}" -H "Content-Type: application/json" \
      -d "{\"file_id\":\"$(cut -f3 <<<"$old")\"}" "$HUB/api/v1/knowledge/$KNOWLEDGE_ID/file/remove" >/dev/null || true
  fi
  fid=$(curl -fs -X POST "${AUTH[@]}" -F "file=@$f" "$HUB/api/v1/files/" | python3 -c 'import sys,json;print(json.load(sys.stdin)["id"])')
  curl -fs -X POST "${AUTH[@]}" -H "Content-Type: application/json" \
    -d "{\"file_id\":\"$fid\"}" "$HUB/api/v1/knowledge/$KNOWLEDGE_ID/file/add" >/dev/null
  grep -v -P "^\Q$name\E\t" "$STATE" > "$STATE.tmp" || true
  printf '%s\t%s\t%s\n' "$name" "$sha" "$fid" >> "$STATE.tmp"; mv "$STATE.tmp" "$STATE"
  echo "synced     $name"
done
echo "Done. Attach 'YupZ0 Memory' to each brain in Workspace > Models > Knowledge if you haven't."
