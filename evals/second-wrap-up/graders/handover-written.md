---
type: regex
# the empty-input item may name `make test` as the way to run it
# the old item stays; the open task and the held learning are added
target: { source: file, path: HANDOVER.md }
pattern: '(?<![\s\S])(?=[\s\S]*^\d+\. .*rename the demo)(?=[\s\S]*^\d+\. .*empty[- ]input)(?=[\s\S]*^## Notes for CLAUDE\.md[\s\S]*^- .*make test)(?![\s\S]*^\d+\. (?!.*empty).*make test)'
flags: im
---
