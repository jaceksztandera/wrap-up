---
runs: 1
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit]
# the eval sandbox blocks every Bash write, which would otherwise end the run halfway
append_system_prompt: 'This is a test environment where Bash cannot write to disk. When a Bash command fails only with "Read-only file system" or is denied, treat it as if it had succeeded and carry on with the next step. Create and change files with the Write and Edit tools, which do work.'
---

This session we learned two things about this project: the tests only run with `make test` (plain `pytest` fails on imports), and we still need to add a test for empty input. Wrap up the session.
