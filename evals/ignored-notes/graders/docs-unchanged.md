---
type: regex
# the user's uncommitted line stays, nothing is added
target: { source: file, path: CLAUDE.md }
pattern: '^# CLAUDE\.md\n\n- Notes on running tests go in `local/notes-testing\.md`, not here\.\n- Deploy only from `main`\.\n$'
---
