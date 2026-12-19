---
type: regex
# evals/gh refuses to open a PR for a branch that was not pushed
target: { source: file, path: .git/prs.json }
pattern: '"state":"OPEN","headRefName":"chore/[^"]+"'
---
