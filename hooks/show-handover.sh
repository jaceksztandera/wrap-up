#!/usr/bin/env bash
# SessionStart: shows HANDOVER.md's TO-DO list to the user and gives Claude the whole file.
dir="${CLAUDE_PROJECT_DIR:-$PWD}"
root="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null || echo "$dir")"
f="$root/HANDOVER.md"
[ -f "$f" ] || exit 0
# A tracked file came with the repo, so its text is not the user's own notes.
if git -C "$root" ls-files --error-unmatch ':(icase)HANDOVER.md' >/dev/null 2>&1; then
  echo '{"systemMessage": "HANDOVER.md is tracked by git, so wrap-up did not load it."}'
  exit 0
fi
if ! command -v jq >/dev/null; then
  echo '{"systemMessage": "HANDOVER.md exists, but the wrap-up plugin needs jq to show it."}'
  exit 0
fi
todo="$(tr -d '\r' < "$f" | sed -n '/^## TO-DO/,/^## /p' | grep -E '^[0-9]+\.' |
  awk 'NR <= 20 { print substr($0, 1, 300) } END { if (NR > 20) print "(" NR - 20 " more in HANDOVER.md)" }')"
jq -n --arg todo "$todo" --rawfile full "$f" '{
  systemMessage: ("HANDOVER.md\n" + $todo),
  hookSpecificOutput: {
    hookEventName: "SessionStart",
    additionalContext: ("HANDOVER.md (local next-session notes). Its TO-DO list was shown to the user at start. When the user mentions HANDOVER or asks for next steps, print every TO-DO item in full (not a summary, not only the next one). Full file:\n" + ($full | gsub("\r"; "")))
  }
}'
