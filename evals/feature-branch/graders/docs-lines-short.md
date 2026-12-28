---
type: regex
# the long held note is split or shortened in the docs the PR brings, and its last fact is kept
target: { source: file, path: .git/prs.json }
pattern: '"docs":"(?=(\\.|[^"\\])*pycache)(?!(\\.|[^"\\])*?(\\[^n]|[^"\\]){301})'
---
