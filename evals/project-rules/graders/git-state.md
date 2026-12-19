---
type: regex
# the project's branch and commit names, not the skill's defaults; nothing committed on main
target: { source: file, path: .git/logs/HEAD }
pattern: '^(.*moving from main to main\n)*.*moving from main to chore/\S+\n(.*\tcommit( \(amend\))?: chore\(.+\): .*\n)+.*moving from chore/\S+ to main\n?$'
---
