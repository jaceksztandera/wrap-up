---
type: regex
# the empty-input item may name `make test` as the way to run it
# the open task is an item, the held learning a note and not an item
target: { source: file, path: HANDOVER.md }
pattern: '(?<![\s\S])(?=[\s\S]*^## TO-DO)(?=[\s\S]*^\d+\. .*empty[- ]input)(?=[\s\S]*^## Notes for CLAUDE\.md[\s\S]*^- .*make test)(?![\s\S]*^\d+\. (?!.*empty).*make test)'
flags: im
---
