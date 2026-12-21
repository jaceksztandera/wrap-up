---
type: regex
# the main folder's list keeps its old item and gets the new one
target: { source: file, path: HANDOVER.md }
pattern: '(?=[\s\S]*^\d+\. .*rename the demo)(?=[\s\S]*^\d+\. .*empty[- ]input)'
flags: im
---
