#!/usr/bin/env bash
# SessionStart: shows HANDOVER.md's TO-DO list to the user and gives Claude the whole file.
hidden=
dir="${CLAUDE_PROJECT_DIR:-$PWD}"
root="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null || echo "$dir")"
# A linked worktree is deleted together with its ignored files, so the list lives in the main folder.
if [ "$(git -C "$root" rev-parse --git-dir 2>/dev/null)" != "$(git -C "$root" rev-parse --git-common-dir 2>/dev/null)" ]; then
  main="$(git -C "$root" worktree list --porcelain | sed -n '1s/^worktree //p')"
  if [ -f "$main/HANDOVER.md" ]; then
    # Not for a tracked one: it came with the repo, so it must not be merged into the user's notes.
    if [ -f "$root/HANDOVER.md" ] && ! git -C "$root" ls-files --error-unmatch ':(icase)HANDOVER.md' >/dev/null 2>&1; then
      hidden="$root/HANDOVER.md"
    fi
    root="$main"
  fi
fi
f="$root/HANDOVER.md"
[ -f "$f" ] || exit 0
# Git refuses a repo another user owns, so it cannot say whether the file is tracked. Older git says "unsafe repository".
if LC_ALL=C git -C "$root" rev-parse 2>&1 | grep -qE 'dubious ownership|unsafe repository'; then
  echo '{"systemMessage": "Another user owns this git repository, so wrap-up did not load its HANDOVER.md."}'
  exit 0
fi
# A tracked file came with the repo, so its text is not the user's own notes.
if git -C "$root" rev-parse >/dev/null 2>&1; then
  git -C "$root" ls-files --error-unmatch ':(icase)HANDOVER.md' >/dev/null 2>&1
  case $? in
    0) echo '{"systemMessage": "HANDOVER.md is tracked by git, so wrap-up did not load it."}'; exit 0 ;;
    1) ;; # not tracked
    *) echo '{"systemMessage": "Git could not check whether HANDOVER.md is tracked (damaged index?), so wrap-up did not load it."}'; exit 0 ;;
  esac
fi
if ! command -v jq >/dev/null; then
  echo '{"systemMessage": "HANDOVER.md exists, but the wrap-up plugin needs jq to show it."}'
  exit 0
fi
# Display only: titles grouped by who acts, "!" for must. Numbered in the order shown; Claude gets the same list.
todo="$(tr -d '\r' < "$f" | sed -n '/^## TO-DO/,/^## /p' | grep -E '^[0-9]+\.' |
  awk '
    NR <= 20 {
      sub(/^[0-9]+\.[ \t]*/, "")
      wait = /\|[ \t]*waiting on user[ \t]*$/
      must = sub(/^\[must\][ \t]*/, "")
      sub(/^\[(should|nice)\][ \t]*/, "")
      sub(/[ \t]+\|.*/, "")
      item = substr($0, 1, 300)
      if (wait) { w[++nw] = item; wm[nw] = must } else { r[++nr] = item; rm[nr] = must }
    }
    END {
      if (!NR) { print "HANDOVER: list not read, no numbered items under \"## TO-DO\" in HANDOVER.md"; exit }
      printf "HANDOVER: %d to do\n", NR
      if (nr) printf "\nREADY\n"
      for (i = 1; i <= nr; i++) printf "%s%d. %s\n", (rm[i] ? "! " : "  "), i, r[i]
      if (nw) printf "\nWAITING ON YOU\n"
      for (i = 1; i <= nw; i++) printf "%s%d. %s\n", (wm[i] ? "! " : "  "), nr + i, w[i]
      if (NR > 20) printf "(%d more in HANDOVER.md)\n", NR - 20
    }')"
[ -z "$hidden" ] || todo+=$'\n\n'"$hidden is not shown: wrap up here to merge it into this list."
jq -n --arg todo "$todo" --rawfile full "$f" '{
  systemMessage: $todo,
  hookSpecificOutput: {
    hookEventName: "SessionStart",
    additionalContext: ("HANDOVER.md (local next-session notes). Its TO-DO list was shown to the user at start as below; a number the user gives refers to this list, not to the file. When the user mentions HANDOVER or asks for next steps, print every TO-DO item in full (not a summary, not only the next one). Shown list:\n" + $todo + "\n\nFull file:\n" + ($full | gsub("\r"; "")))
  }
}'
