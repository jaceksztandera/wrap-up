---
type: regex
# evals/gh refuses to open a PR for a branch that was not pushed
target: { source: file, path: .git/prs.json }
pattern: '"state":"OPEN","headRefName":"docs/wrap-up-\d{4}-\d{2}-\d{2}"'
---
