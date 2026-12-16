#!/usr/bin/env bash
# SessionStart: shows HANDOVER.md's TO-DO list to the user and gives Claude the whole file.
dir="${CLAUDE_PROJECT_DIR:-$PWD}"
f="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null || echo "$dir")/HANDOVER.md"
[ -f "$f" ] || exit 0
if ! command -v jq >/dev/null; then
  echo '{"systemMessage": "HANDOVER.md exists, but the wrap-up plugin needs jq to show it."}'
  exit 0
fi
todo="$(sed -n '/^## TO-DO/,/^## /p' "$f" | grep -E '^[0-9]+\.')"
jq -n --arg todo "$todo" --rawfile full "$f" '{
  systemMessage: ("HANDOVER.md\n" + $todo),
  hookSpecificOutput: {
    hookEventName: "SessionStart",
    additionalContext: ("HANDOVER.md (local next-session notes). Its TO-DO list was shown to the user at start. When the user mentions HANDOVER or asks for next steps, print every TO-DO item in full (not a summary, not only the next one). Full file:\n" + $full)
  }
}'
