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
echo ok
