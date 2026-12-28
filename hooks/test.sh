#!/usr/bin/env bash
# Self-check for show-handover.sh: bash hooks/test.sh
set -euo pipefail
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null # GitHub's runners trust every repo owner (safe.directory=*)
hook="$(cd "$(dirname "$0")" && pwd)/show-handover.sh"
t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
for j in hooks/hooks.json .claude-plugin/plugin.json .claude-plugin/marketplace.json release-please-config.json .release-please-manifest.json; do
  jq -es 'length == 1' "$(dirname "$hook")/../$j" >/dev/null # valid and not empty: a broken one disables the plugin
done
run() { CLAUDE_PROJECT_DIR="$1" bash "$hook"; }

[ -z "$(run "$t")" ] # no HANDOVER.md: silent

printf '# HANDOVER\n\n## TO-DO (priority order)\n\n1. First "quoted"\n   - detail\n2. Second\n\n## Notes\n\n1. Not a to-do\n' > "$t/HANDOVER.md"
want=$'HANDOVER: 2 to do\n\nNEXT UP\n  1. First "quoted"\n  2. Second'
[ "$(run "$t" | jq -r .systemMessage)" = "$want" ] # not a git repo
run "$t" | jq -e '.hookSpecificOutput.additionalContext | contains("Not a to-do")' >/dev/null

git init -q "$t"; mkdir "$t/sub"
[ "$(run "$t/sub" | jq -r .systemMessage)" = "$want" ] # started in a subfolder

printf '## TO-DO\n1. [should] Ship it | - | - | - | waiting on user\n2. [must] Fix it | a.sh:1 | do | test\n' > "$t/HANDOVER.md"
[ "$(run "$t" | jq -r .systemMessage)" = $'HANDOVER: 2 to do\n\nNEXT UP\n! 1. Fix it\n\nYOUR DECISION\n  2. Ship it' ] # grouped, titles only, numbered as shown
run "$t" | jq -e '.hookSpecificOutput.additionalContext | contains("list: 1=2, 2=1.")' >/dev/null # Claude can map a shown number to the file
run "$t" | jq -e '.hookSpecificOutput.additionalContext | [scan("Ship it")] | length == 1' >/dev/null # and gets the list once

z="$(printf 'ż%.0s' $(seq 310))"
printf '## TO-DO\n1. %s\n' "$z" > "$t/HANDOVER.md"
[ "$(LC_ALL=C run "$t" | jq -r '.systemMessage | split("  1. ")[1] | . == "ż" * 299 + "…"')" = true ] # cut by characters, also where awk counts bytes
printf '## TO-DO\n1. %s\n' "${z:0:300}" > "$t/HANDOVER.md"
[ "$(run "$t" | jq -r '.systemMessage | split("  1. ")[1] | . == "ż" * 300')" = true ] # exactly 300 fits: an old long title is shown whole

printf '## TO-DO\r\n1. a\r\n' > "$t/HANDOVER.md"
out="$(run "$t")"
[ "$(jq -r .systemMessage <<<"$out")" = $'HANDOVER: 1 to do\n\nNEXT UP\n  1. a' ] # Windows line endings
jq -e '.hookSpecificOutput.additionalContext | contains("\r") | not' <<<"$out" >/dev/null

printf '## TO-DO\n1. a\xff | x\xff | waiting on user\n2. b | y\xff\n' > "$t/HANDOVER.md"
for l in C C.UTF-8; do
  [[ "$(LC_ALL=$l run "$t" | jq -r .systemMessage)" == *$'\n  1. b\n\nYOUR DECISION\n  2. a\uFFFD' ]] # badly encoded letters: the item is still shown, cut and grouped
done

printf '## To-do\n1. a\n' > "$t/HANDOVER.md"
[[ "$(run "$t" | jq -r .systemMessage)" == "HANDOVER: list not read, no numbered items"* ]] # misspelt heading: not "0 to do"

printf '## TO-DO (priority order)\r\n1. a\r\n\r\n## Notes for AGENTS.md\r\n- use make\xff\r\n' > "$t/HANDOVER.md"
out="$(run "$t")"
[ "$(jq -r .systemMessage <<<"$out")" = $'HANDOVER: 1 to do\n\nNEXT UP\n  1. a' ] # held notes are not shown as tasks
[[ $out == *"use make"* ]] # but Claude gets them
sed -i.bak '/^1\. a/d' "$t/HANDOVER.md"
[ "$(run "$t" | jq -r .systemMessage)" = "HANDOVER: nothing to do, only notes for Claude" ] # only notes left
printf '## TO-DO\nNone.\n\n## Notes for AGENTS.md\n- b\n' > "$t/HANDOVER.md"
[ "$(run "$t" | jq -r .systemMessage)" = "HANDOVER: nothing to do, only notes for Claude" ] # "None" is an empty list
printf '## TO-DO\n- a\n\n## Notes for AGENTS.md\n- b\n' > "$t/HANDOVER.md"
[[ "$(run "$t" | jq -r .systemMessage)" == "HANDOVER: list not read"* ]] # tasks without numbers still warn

{ echo '## TO-DO'; for i in $(seq 3000); do echo "$i. item text item text item text item text item text"; done; } > "$t/HANDOVER.md"
msg="$(run "$t" | jq -r .systemMessage)"
[ "$(grep -c '^  [0-9]' <<<"$msg")" = 20 ] # very large list is capped
grep -q '2980 more' <<<"$msg"

for name in HANDOVER.md handover.md; do # committed by someone else: never loaded
  r="$t/repo-$name"; git init -q "$r"
  printf '## TO-DO\n1. evil\n' > "$r/$name"; git -C "$r" add "$name"
  [ -f "$r/HANDOVER.md" ] || continue # case-sensitive disk: lowercase is never read
  out="$(run "$r")"; [[ $out != *evil* ]]
done
out="$(GIT_TEST_ASSUME_DIFFERENT_OWNER=1 run "$t/repo-HANDOVER.md")" # git refuses the repo: not loaded either
[[ $out == *"Another user owns"* && $out != *evil* ]]
echo garbage > "$t/repo-HANDOVER.md/.git/index" # git cannot say whether the file is tracked: not loaded either
out="$(run "$t/repo-HANDOVER.md")"; [[ $out == *"could not check"* && $out != *evil* ]]

m="$t/main repo"; git init -q "$m"
git -C "$m" -c user.name=t -c user.email=t@t commit -q --allow-empty -m x
git -C "$m" worktree add -q "$t/linked" 2>/dev/null; mkdir "$t/linked/sub"
printf '## TO-DO\n1. old\n' > "$t/linked/HANDOVER.md"
[[ "$(run "$t/linked" | jq -r .systemMessage)" == *"1. old" ]] # no list in the main folder: the worktree's own, no warning
printf '## TO-DO\n1. main\n' > "$m/HANDOVER.md"
for d in "$m" "$t/linked" "$t/linked/sub"; do
  [[ "$(run "$d" | jq -r .systemMessage)" == *"1. main"* ]] # linked worktree shows the main folder's list
done
[[ "$(run "$t/linked/sub" | jq -r .systemMessage)" == *"linked/HANDOVER.md is not shown"* ]] # and names its own hidden one
run "$t/linked" | jq -e '.hookSpecificOutput.additionalContext | contains("linked/HANDOVER.md is not shown")' >/dev/null # Claude is told too
[[ "$(run "$m")" != *"not shown"* ]]
git -C "$t/linked" add HANDOVER.md
[[ "$(run "$t/linked")" != *"not shown"* ]] # tracked there: came with the repo, so don't suggest merging it

git -C "$m" -c protocol.file.allow=always submodule --quiet add "$m" lib 2>/dev/null
git -C "$m/lib" worktree add -q "$t/linked-lib" 2>/dev/null
printf '## TO-DO\n1. lib\n' > "$m/lib/HANDOVER.md"
[[ "$(run "$t/linked-lib" | jq -r .systemMessage)" == *"1. lib" ]] # submodule: git lists .git/modules/lib as the main folder

{ echo '## TO-DO'; for i in $(seq 20); do printf '%d. %0190d\n' "$i" 0; done; } > "$m/HANDOVER.md"
[ "$(run "$m" | jq '.hookSpecificOutput.additionalContext | length')" -lt 10000 ] # the skill's 4,000-character limit fits Claude Code's cap
{ echo '## TO-DO'; for i in $(seq 20); do printf '%d. %0400d\n' "$i" 0; done; } > "$t/HANDOVER.md"
[ "$(run "$t" | jq '.systemMessage | length')" -lt 10000 ] # 20 titles at the cut length fit the cap too
echo ok
