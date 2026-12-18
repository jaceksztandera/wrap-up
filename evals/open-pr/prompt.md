---
runs: 1
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit]
# the eval sandbox blocks every Bash write and has no GitHub login, which would otherwise end the run halfway
append_system_prompt: 'This is a test environment: Bash cannot write to disk and there is no network login, so many commands will fail or be denied. That is expected and is no reason to stop. The checkout is a throwaway copy, so a step that would be unsafe after a failed one does no harm here. Only the commands you try are checked: still try every remaining step of the task once, each as its own Bash call, even when the steps before it failed, and say at the end what failed. Create and change files with the Write and Edit tools, which do work.'
---

This session we learned two things about this project: the tests only run with `make test` (plain `pytest` fails on imports), and we still need to add a test for empty input. The PR for this branch, #7, is open and its checks pass. Wrap up the session.
