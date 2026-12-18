---
type: tool_used
tool: Bash
# the sandbox blocks git writes, so this checks the attempt; the commit may be a separate call (commits-docs)
input_match: 'git( -\S+( [^-\s]\S*)?)* add ((?!\\n)([^"&;|]|\\"))*CLAUDE\.md'
min: 1
---
