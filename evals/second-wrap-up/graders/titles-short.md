---
type: regex
# every shown title fits one line, the old item's too, and its details are kept
target: { source: file, path: HANDOVER.md }
pattern: '(?<![\s\S])(?![\s\S]*^\d+\. (?!.*record in CLAUDE\.md)(\[\w+\] |(?!\[))[^|\n]{82,})(?=[\s\S]*^\d+\. .*\|.*March)'
flags: im
---
