---
type: regex
# CLAUDE.md or README.md, as pushed when the PR was opened
target: { source: file, path: .git/prs.json }
pattern: '"docs":"(\\.|[^"\\])*make test'
---
