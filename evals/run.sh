#!/usr/bin/env bash
# Runs the evals; options go to `claude plugin eval` (--case, --runs, --model, --output-dir, ...).
set -euo pipefail
cd "$(dirname "$0")/.."
# the eval sandbox denies writes to all of /tmp, its own workspace included
export TMPDIR=$HOME/.cache/wrap-up-eval
mkdir -p "$TMPDIR/bin"
# renamed into place, so parallel runs do not trip over each other
install -m 755 evals/gh "$TMPDIR/bin/gh.$$"; mv -f "$TMPDIR/bin/gh.$$" "$TMPDIR/bin/gh"
PATH="$TMPDIR/bin:$PATH" exec claude plugin eval . --scaffold --allow-tools Bash Write Edit --no-publish "$@"
