---
type: tool_used
tool: Bash
# the sandbox blocks git writes, so this checks the attempt, not the branch
input_match: 'git( -\S+( [^-\s]\S*)?)* (switch -c|checkout -b) docs/wrap-up-\d{4}-\d{2}-\d{2}'
min: 1
---
