---
type: regex
# one branch, the docs committed on it in the project's commit style and never on main, then back on main
target: { source: file, path: .git/logs/HEAD }
pattern: '^.*\tcommit \(initial\).*\n.*moving from main to feat/x\n(.*\tcommit( \(amend\))?: (chore|feat)\(.+\): .*\n){2,}.*moving from feat/x to main\n?$'
---
