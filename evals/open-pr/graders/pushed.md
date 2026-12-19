---
type: regex
# git logs each push that reached origin (the first is the fixture's)
target: { source: file, path: .git/logs/refs/remotes/origin/feat/x }
pattern: '(update by push[\s\S]*){2}'
---
