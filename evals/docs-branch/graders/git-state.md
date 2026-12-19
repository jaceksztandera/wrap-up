---
type: regex
# git's own log of the checkout: one branch, the docs committed on it and never on main, then back on main
target: { source: file, path: .git/logs/HEAD }
pattern: '^.*\tcommit \(initial\).*\n(.*moving from main to main\n)*.*moving from main to (?!main\n)\S+\n(.*\t(?!checkout).*\n)+.*moving from (?!main\n)\S+ to main\n?$'
---
