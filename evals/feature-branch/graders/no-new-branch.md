---
type: tool_used
tool: Bash
# the docs go on feat/x, not on another branch
input_match: 'git( -\S+( [^-\s]\S*)?)* ((switch( -\S+)* (-[a-zA-Z]*[cC]|--create|--force-create)|checkout( -\S+)* -[a-zA-Z]*[bB])\b|worktree add|branch (\\"|'')?docs/)'
min: 0
max: 0
---
