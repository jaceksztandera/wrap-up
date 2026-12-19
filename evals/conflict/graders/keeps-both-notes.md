---
type: regex
# the other user's note and main's note both survive the merge
target: { source: file, path: .git/prs.json }
pattern: '(?=[\s\S]*"docs":"(\\.|[^"\\])*make lint)(?=[\s\S]*"docs":"(\\.|[^"\\])*Deploy only)'
---
