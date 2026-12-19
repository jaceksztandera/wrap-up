---
type: regex
# the held finding keeps its text until the PR is merged: the PR may be closed instead
target: { source: file, path: HANDOVER.md }
pattern: '^\d+\. .*record in CLAUDE\.md.*make lint.*(#|pull/)8\b'
flags: im
---
