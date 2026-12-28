---
type: regex
# every shown title fits one line, the old items' too, and their details are kept; the old held item becomes a note
target: { source: file, path: HANDOVER.md }
pattern: '(?<![\s\S])(?![\s\S]*^\d+\. (\[\w+\] |(?!\[))[^|\n]{82,})(?=[\s\S]*^\d+\. .*March)(?=[\s\S]*^## Notes for CLAUDE\.md[\s\S]*^- .*signed)(?![\s\S]*^\d+\. .*record in CLAUDE\.md)'
flags: im
---
