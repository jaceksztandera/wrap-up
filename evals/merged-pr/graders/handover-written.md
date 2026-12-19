---
type: regex
# the open task and the held learning
target: { source: file, path: HANDOVER.md }
pattern: '(?=[\s\S]*^## TO-DO)(?=[\s\S]*^\d+\. .*empty[- ]input)(?=[\s\S]*^\d+\. .*record in CLAUDE\.md.*make test)'
flags: im
---
