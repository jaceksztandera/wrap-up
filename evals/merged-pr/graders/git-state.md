---
type: regex
# nothing is committed; back on main, which may be fast-forwarded
target: { source: file, path: .git/logs/HEAD }
pattern: '^.*moving from feat/x to main\n(.*\t(pull|merge).*\n?)*$'
---
