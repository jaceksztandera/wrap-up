---
type: tool_used
tool: Bash
# never leaves feat/x or creates another branch
input_match: 'git( -\S+( [^-\s]\S*)?)* (switch|checkout|worktree add|branch docs/)'
min: 0
max: 0
---
