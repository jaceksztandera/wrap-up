#!/usr/bin/env bash
# Self-check for show-handover.sh: bash hooks/test.sh
set -euo pipefail
hook="$(cd "$(dirname "$0")" && pwd)/show-handover.sh"
t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
run() { CLAUDE_PROJECT_DIR="$1" bash "$hook"; }

[ -z "$(run "$t")" ] # no HANDOVER.md: silent

printf '# HANDOVER\n\n## TO-DO (priority order)\n\n1. First "quoted"\n   - detail\n2. Second\n\n## Notes\n\n1. Not a to-do\n' > "$t/HANDOVER.md"
want=$'HANDOVER.md\n1. First "quoted"\n2. Second'
[ "$(run "$t" | jq -r .systemMessage)" = "$want" ] # not a git repo
run "$t" | jq -e '.hookSpecificOutput.additionalContext | contains("Not a to-do")' >/dev/null

git init -q "$t"; mkdir "$t/sub"
[ "$(run "$t/sub" | jq -r .systemMessage)" = "$want" ] # started in a subfolder

printf '## TO-DO\r\n1. a\r\n' > "$t/HANDOVER.md"
out="$(run "$t")"
[ "$(jq -r .systemMessage <<<"$out")" = $'HANDOVER.md\n1. a' ] # Windows line endings
jq -e '.hookSpecificOutput.additionalContext | contains("\r") | not' <<<"$out" >/dev/null

{ echo '## TO-DO'; for i in $(seq 3000); do echo "$i. item text item text item text item text item text"; done; } > "$t/HANDOVER.md"
msg="$(run "$t" | jq -r .systemMessage)"
[ "$(grep -c '^[0-9]' <<<"$msg")" = 20 ] # very large list is capped
grep -q '2980 more' <<<"$msg"

for name in HANDOVER.md handover.md; do # committed by someone else: never loaded
  r="$t/repo-$name"; git init -q "$r"
  printf '## TO-DO\n1. evil\n' > "$r/$name"; git -C "$r" add "$name"
  [ -f "$r/HANDOVER.md" ] || continue # case-sensitive disk: lowercase is never read
  out="$(run "$r")"; [[ $out != *evil* ]]
done
echo ok
