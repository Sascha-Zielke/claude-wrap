#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

reject() {
  if "$@" >/dev/null 2>&1; then
    echo "Expected failure: $*" >&2
    exit 1
  fi
}

notes="$tmp/notes"
mkdir -p "$notes/daily" "$tmp/other"
printf 'sample-id\n' > "$notes/.vault-id"
printf 'User\nEnglish\n1\n1\n' | WRAP_OUT="$tmp/chat.md" bash install.sh >/dev/null
grep -q '^disable-model-invocation: true$' "$tmp/chat.md"
reject python3 wrap.py append --profile "$tmp/chat.data/profile.json" --target daily --key one <<< 'entry'

answers=$(printf 'User\nEnglish\n2\n%s\ndaily\n\ntasks.md\n\ny\n1\n' "$notes")
printf '%s\n' "$answers" | WRAP_OUT="$tmp/notes.md" bash install.sh >/dev/null
profile="$tmp/notes.data/profile.json"
cp "$tmp/notes.md" "$tmp/original.md"
reject env WRAP_OUT="$tmp/notes.md" bash install.sh <<< "$answers"$'\nn'
cmp "$tmp/notes.md" "$tmp/original.md"
printf '%s\ny\n' "$answers" | WRAP_OUT="$tmp/notes.md" bash install.sh >/dev/null
cmp "$tmp/notes.md.bak" "$tmp/original.md"

writer=(python3 wrap.py append --profile "$profile" --target daily --date 2026-01-01)
"${writer[@]}" --key one <<< 'first entry' >/dev/null
"${writer[@]}" --key one <<< 'duplicate entry' >/dev/null
grep -q '^first entry$' "$notes/daily/2026-01-01.md"
reject grep -q '^duplicate entry$' "$notes/daily/2026-01-01.md"
reject python3 wrap.py append --profile "$profile" --target unknown --key no <<< 'entry'
ln -s "$tmp/other/external.md" "$notes/tasks.md"
reject python3 wrap.py append --profile "$profile" --target tasks --key no <<< 'entry'
test ! -e "$tmp/other/external.md"
mv "$notes" "$tmp/offline"
mkdir -p "$notes/daily"
printf 'different-id\n' > "$notes/.vault-id"
reject "${writer[@]}" --key other <<< 'wrong vault'
test ! -e "$notes/daily/2026-01-01.md"

python3 - "$tmp" <<'PY'
import json
from pathlib import Path
import sys

root = Path(sys.argv[1])
stamp = "2026-01-01T10:00:00Z"
rows = [{"type": "session_meta", "payload": {"id": "sample", "cwd": str(root), "timestamp": stamp}}]
for number in ("one", "two"):
    rows += [
        {"type": "response_item", "timestamp": stamp, "payload": {"type": "message", "role": "user", "content": [{"text": number}]}},
        {"type": "event_msg", "timestamp": stamp, "payload": {"type": "task_complete", "last_agent_message": "done"}},
    ]
(root / "session.jsonl").write_text("".join(json.dumps(row) + "\n" for row in rows), encoding="utf-8")
PY
importer=(python3 wrap.py import-codex --log "$tmp/session.jsonl" --since 2026-01-01T09:00:00Z --until 2026-01-01T11:00:00Z)
"${importer[@]}" --worktree "$tmp" | python3 -c 'import json,sys; assert [t["task"] for t in json.load(sys.stdin)["turns"]] == ["one", "two"]'
reject "${importer[@]}" --worktree "$tmp/other"
reject python3 wrap.py import-codex --log "$tmp/session.jsonl" --worktree "$tmp" --since 2026-01-02T09:00:00Z --until 2026-01-02T11:00:00Z

echo "OK"
