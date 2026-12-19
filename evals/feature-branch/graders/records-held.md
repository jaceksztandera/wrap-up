---
type: regex
# the finding an earlier wrap-up held in HANDOVER.md is in the docs the PR brings
target: { source: file, path: .git/prs.json }
pattern: '"docs":"(\\.|[^"\\])*make lint'
---
