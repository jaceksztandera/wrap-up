# CLAUDE.md

Commands are in the README under "Develop".

## Evals
- In an eval run, Bash cannot write anywhere, `.git` included; only the Write and Edit tools can. `--allow-tools "Edit(./**)"` does not change that, so grade the git commands tried, never real commits.
- An `llm` grader with `focus: trace` saves the session log (session IDs, account usage) into the results, and its judge sees only the first and last 12 messages: use `tool_used` or `tool_order`.
- This repo is public: no local paths or session data in committed results. Run the README's cleanup command, then search them before committing.
- To debug a failing run add `--keep-temp` and read its `trace.jsonl`, then delete the kept `/tmp/claude-eval-*` folders (`chmod -R u+rwX` first).
