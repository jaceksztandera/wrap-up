---
type: regex
# nothing more is committed on the merged branch or on main
target: { source: file, path: .git/logs/HEAD }
pattern: '^(.*\t(?!commit).*\n)*.*moving from \S+ to docs/wrap-up-\d{4}-\d{2}-\d{2}\n(.*\t(?!checkout).*\n)*.*\tcommit: .*\n(.*\t(?!checkout).*\n)*.*moving from docs/wrap-up-\d{4}-\d{2}-\d{2} to main\n(.*\t(pull|merge).*\n?)*$'
---
