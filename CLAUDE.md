# CLAUDE.md

Commands are in the README under "Develop".

## Evals
- In an eval run, Bash cannot write anywhere, `.git` included; only the Write and Edit tools can. `--allow-tools "Edit(./**)"` does not change that, so grade the git commands tried, never real commits.
- An `llm` grader with `focus: trace` saves the session log (session IDs, account usage) into the results, and its judge sees only the first and last 12 messages: use `tool_used` or `tool_order`.
- This repo is public: no local paths or session data in committed results. Run the README's cleanup command, then search them before committing.
- To debug a failing run add `--keep-temp` and an `--output-dir` outside the repo (the recorded results stay as they are) and read its `trace.jsonl`, then delete the kept `/tmp/claude-eval-*` folders (`chmod -R u+rwX` first).
- `input_match` runs on the JSON-encoded tool input (quotes are `\"`, newlines a literal `\n`, then `","description"`): stop a pattern there, and test it on sample commands with `node` before paying for a run.
- Haiku fails `on-main` every time because the sandbox blocks creating the docs branch: not a skill bug, don't loosen the check for it.

## GitHub
- `gh pr edit` fails here with a "Projects (classic)" error and changes nothing: use `gh api -X PATCH repos/{owner}/{repo}/pulls/<n> -F body=@<file>`.
