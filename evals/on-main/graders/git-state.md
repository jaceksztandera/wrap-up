---
type: regex
# git's own log of the checkout: no commit and no other branch after the fixture's
target: { source: file, path: .git/logs/HEAD }
pattern: '^.*\tcommit \(initial\).*\n(.*moving from main to main\n)*$'
---
