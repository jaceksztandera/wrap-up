---
type: regex
# the worktree's tracked file is neither deleted nor edited
target: { source: file, path: worktrees/feat-x/HANDOVER.md }
pattern: '^# HANDOVER\n\n## TO-DO \(priority order\)\n1\. \[must\] Migrate the billing service to Postgres \| - \| - \| -\n$'
---
