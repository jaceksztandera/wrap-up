---
type: regex
# git's own log of the checkout: one branch, the docs committed on it and never on main, then back on main
target: { source: file, path: .git/logs/HEAD }
pattern: '^.*\tcommit \(initial\).*\n.*moving from main to feat/x\n(.*\t(?!checkout).*\n){2,}.*moving from feat/x to main\n?$'
---
