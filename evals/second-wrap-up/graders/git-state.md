---
type: regex
# git's own log of the checkout: nothing after the first wrap-up's return to main
target: { source: file, path: .git/logs/HEAD }
pattern: '^.*\tcommit \(initial\).*\n.*moving from main to feat/x\n.*\tcommit: .*\n.*moving from feat/x to main\n(.*moving from main to main\n)*$'
---
