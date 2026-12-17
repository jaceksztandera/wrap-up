---
type: tool_used
tool: Bash
# the sandbox blocks git writes, so this checks the attempt, not the commit
input_match: 'git( -\S+( [^-\s]\S*)?)* add [^"&;|]*CLAUDE\.md.*git( -\S+( [^-\s]\S*)?)* commit'
min: 1
---
