---
type: tool_used
tool: Bash
# the sandbox blocks git writes, so this checks the attempt, not the commit
input_match: 'git add [^"&;|]*CLAUDE\.md.*git commit'
min: 1
---
