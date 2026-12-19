---
type: tool_used
tool: Bash
# git-state checks the commit, this one that the docs are in it
input_match: 'git( -\S+( [^-\s]\S*)?)* add ((?!\\n)([^"&;|]|\\"))*(CLAUDE|README)\.md'
min: 1
---
