---
type: tool_order
before:
  tool: Bash
  input_match: 'git( -\S+( [^-\s]\S*)?)* (switch -c|checkout -b) (\\")?docs/wrap-up-(\d{4}-\d{2}-\d{2}|\$\(date)'
after:
  tool: Bash
  input_match: 'git( -\S+( [^-\s]\S*)?)* commit'
---
