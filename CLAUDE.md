# CLAUDE.md

Commands are in the README under "Develop".

## Evals
- In an eval run, Bash cannot write anywhere, `.git` included; only the Write and Edit tools can. `--allow-tools "Edit(./**)"` does not change that, so grade the git commands tried, never real commits.
- An `llm` grader with `focus: trace` saves the session log (session IDs, account usage) into the results, and its judge sees only the first and last 12 messages: use `tool_used` or `tool_order`.
- This repo is public: no local paths or session data in committed results. Run the README's cleanup command, then search them before committing.
- To debug a failing run add `--keep-temp` and an `--output-dir` outside the repo (the recorded results stay as they are) and read its `trace.jsonl`, then delete the kept `/tmp/claude-eval-*` folders (`chmod -R u+rwX` first).
- `input_match` runs on the JSON-encoded tool input (quotes are `\"`, newlines a literal `\n`, then `","description"`): stop a pattern there, and test it on sample commands with `node` before paying for a run, including ones with options (`git switch -q main`) and quoted paths.
- A fixture's bare `origin` needs `git init --bare -b main`: otherwise its HEAD can name a missing branch, and the skill's `git ls-remote --symref origin HEAD` prints nothing.
- Haiku fails `on-main` in most runs because the sandbox blocks creating the docs branch: not a skill bug, don't loosen the check for it. It also often fails `feature-branch` by skipping the PR or the switch back (cause not traced yet).
- `append_system_prompt` does reach the model, but "treat a failure as success" does not work: models stop and report the failure honestly, and won't switch branches with uncommitted docs. Say instead that the checkout is a throwaway and to try every remaining step.
- Try a change first with `--case <name> --runs 1` on one model (Haiku costs about $0.01 a run) before the full run.

## Hook
- Claude Code caps `additionalContext` and `systemMessage` at 10,000 characters each; above that Claude gets only a file path and a preview of up to 2,000. Check the length when changing the hook's text or the skill's HANDOVER.md limits.
- `GIT_TEST_ASSUME_DIFFERENT_OWNER=1` makes git refuse a repo as if another user owned it: use it to test the hook on such a repo. It has no effect where git config sets `safe.directory = *`, as GitHub's runners do: keep `hooks/test.sh` ignoring system and global git config.

## GitHub
- `gh pr edit` fails here with a "Projects (classic)" error and changes nothing: use `gh api -X PATCH repos/{owner}/{repo}/pulls/<n> -F body=@<file>`.
