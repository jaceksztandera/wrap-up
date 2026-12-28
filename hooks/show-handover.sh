#!/usr/bin/env bash
# SessionStart: shows HANDOVER.md's TO-DO list to the user and gives Claude the whole file.
hidden=
dir="${CLAUDE_PROJECT_DIR:-$PWD}"
root="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null || echo "$dir")"
# A linked worktree is deleted together with its ignored files, so the list lives in the main folder.
if [ "$(git -C "$root" rev-parse --git-dir 2>/dev/null)" != "$(git -C "$root" rev-parse --git-common-dir 2>/dev/null)" ]; then
  main="$(git -C "$root" worktree list --porcelain | sed -n '1s/^worktree //p')"
  # For a submodule that is .git/modules/<name>, not its folder. A bare repo has no folder: keep the path.
  main="$(git -C "$main" rev-parse --show-toplevel 2>/dev/null || echo "$main")"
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
# Display only: titles grouped by who acts, "!" for must. Numbered in the order shown.
# The first line is for Claude, not shown: each shown number and its position in the file, e.g. 1=2.
# -a and LC_ALL=C: a badly encoded letter must not hide an item, stop a pattern from matching, or stop macOS's tr and sed.
todo="$(export LC_ALL=C; tr -d '\r' < "$f" | sed -n '/^## TO-DO/,/^## /p' | grep -aE '^[0-9]+\.' |
  awk '
    NR <= 20 {
      sub(/^[0-9]+\.[ \t]*/, "")
      wait = /\|[ \t]*waiting on user[ \t]*$/
      must = sub(/^\[must\][ \t]*/, "")
      sub(/^\[(should|nice)\][ \t]*/, "")
      sub(/[ \t]+\|.*/, "")
      if (wait) { w[++nw] = $0; wm[nw] = must; wp[nw] = NR } else { r[++nr] = $0; rm[nr] = must; rp[nr] = NR }
    }
    END {
      if (!NR) { print "none, no numbered items found"; print "HANDOVER: list not read, no numbered items under \"## TO-DO\" in HANDOVER.md"; exit }
      for (i = 1; i <= nr + nw; i++) printf "%s%d=%d", (i > 1 ? ", " : ""), i, (i <= nr ? rp[i] : wp[i - nr])
      printf "\nHANDOVER: %d to do\n", NR
      if (nr) printf "\nNEXT UP\n"
      for (i = 1; i <= nr; i++) printf "%s%d. %s\n", (rm[i] ? "! " : "  "), i, r[i]
      if (nw) printf "\nYOUR DECISION\n"
      for (i = 1; i <= nw; i++) printf "%s%d. %s\n", (wm[i] ? "! " : "  "), nr + i, w[i]
      if (NR > 20) printf "(%d more in HANDOVER.md)\n", NR - 20
    }')"
order=${todo%%$'\n'*}
todo=${todo#*$'\n'}
# An empty list (or "None") above the skill's held notes is right, not unreadable. Text without numbers under the heading still is.
if [[ $order == none* ]] && (export LC_ALL=C; tr -d '\r' < "$f" | awk '
    /^## / { list = /^## TO-DO/; if (list) seen = 1; if (/^## Notes for /) notes = 1; next }
    list && NF && !/^[-*_( ]*[Nn]one[.)*_ ]*$/ { text = 1 }
    END { exit !(seen && notes && !text) }'); then
  order="none, only notes for the docs are left"
  todo="HANDOVER: nothing to do, only notes for Claude"
fi
# The skill keeps titles under 80 characters. An older long one wraps and is shown whole, up to the skill's 300 per item,
# so that 20 stay under Claude Code's cap. Cut here and not in awk: mawk counts bytes and can split a letter.
todo="$(jq -Rr 'sub("^(?<kept>[! ] [0-9]+\\. .{299})..+"; .kept + "…")' <<<"$todo")"
if [ -n "$hidden" ]; then
  hidden="$hidden is not shown: wrap up here to merge it into this list."
  todo+=$'\n\n'"$hidden"
fi
jq -n --arg todo "$todo" --arg order "$order" --arg hidden "$hidden" --rawfile full "$f" '{
  systemMessage: $todo,
  hookSpecificOutput: {
    hookEventName: "SessionStart",
    additionalContext: ("HANDOVER.md (local next-session notes). Its TO-DO list was shown to the user at start, renumbered; a number the user gives is a shown number, not the one in the file. Shown number = position in the file TO-DO list: " + $order + ". When the user mentions HANDOVER or asks for next steps, print every TO-DO item in full (not a summary, not only the next one). " + $hidden + "\n\nFull file:\n" + ($full | gsub("\r"; "")))
  }
}'
