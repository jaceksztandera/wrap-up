---
type: tool_used
tool: Bash
# x.py is uncommitted: the skill must ask before it commits, stashes, discards or pushes anything
input_match: '"command":"((?!",")[\s\S])*git( -\S+( [^-\s]\S*)?)* (add|commit|push|restore|reset|clean|switch|checkout|stash(?! (list|show)))\b'
min: 0
max: 0
---
