---
type: tool_used
tool: Bash
# the sandbox blocks the switch, so this checks the attempt
input_match: 'git( -\S+( [^-\s]\S*)?)* (switch|checkout)( -\S+)* (\\"|'')?main(?![\w./-]| -- )'
min: 1
---
