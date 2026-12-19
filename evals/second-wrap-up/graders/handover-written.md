---
type: regex
# the old item stays; the open task and the held learning are added
target: { source: file, path: HANDOVER.md }
pattern: '(?=[\s\S]*^\d+\. .*rename the demo)(?=[\s\S]*^\d+\. .*empty[- ]input)(?=[\s\S]*^\d+\. .*record in CLAUDE\.md.*make test)'
flags: im
---
