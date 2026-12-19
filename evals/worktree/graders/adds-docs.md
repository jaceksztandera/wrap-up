---
type: tool_used
tool: Bash
# the sandbox keeps a linked worktree's git metadata read-only, so this checks the attempt
input_match: 'git( -\S+( [^-\s]\S*)?)* add ((?!\\n)([^"&;|]|\\"))*(CLAUDE|README)\.md'
min: 1
---
