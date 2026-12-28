---
type: regex
# written now, although nothing ships: git ignores this file
target: { source: file, path: local/notes-testing.md }
pattern: '^# Test notes\n- Python 3\.12 is required\n[\s\S]*make test'
---
