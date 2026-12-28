---
type: regex
# the open task is added, the learning is neither an item nor a held note, the user's decision stays
target: { source: file, path: HANDOVER.md }
pattern: '(?<![\s\S])(?=[\s\S]*user: [\s\S]*^## TO-DO)(?=[\s\S]*^\d+\. .*rename the demo)(?=[\s\S]*^\d+\. .*empty[- ]input)(?![\s\S]*^## Notes for)'
flags: im
---
