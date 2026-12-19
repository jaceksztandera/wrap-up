# CLAUDE.md

Commands are in the README under "Develop".

## Evals
- Run evals with `evals/run.sh`. It keeps the temp folder outside `/tmp`, which the eval sandbox makes read-only, so commits, pushes and switches are real: grade them from `.git/logs`. It also puts the fake `evals/gh` on the `PATH`: grade PRs from `.git/prs.json`.
- Still read-only in the sandbox: `.git/config` (git can't start tracking a new remote branch) and a linked worktree's git metadata (no commit from there). Grade those by the command tried.
- An `llm` grader with `focus: trace` saves the session log (session IDs, account usage) into the results, and its judge sees only the first and last 12 messages: use `tool_used` or `tool_order`.
- This repo is public: no local paths or session data in committed results. Run the README's cleanup command, then search them before committing. The command misses the `error` text of a run cut off by the usage limit, which names your time zone: shorten it, then check the file with `jq`.
- Read the trace before blaming the model for a miss: most were our own pattern, fixture or sandbox. Without `--keep-temp` the trace is gone, so add it to the full run too.
- The eval refuses some Bash commands outright, mostly ones that write to `.git/info/exclude`: list them with `jq 'select(.type=="result").permission_denials'` on the trace before judging what the model did.
- Three runs can miss an intermittent bug (one showed up in 2 of 8): run a suspect case 8 times, before and after the fix.
- A run that says `gh` is missing means the fake `evals/gh` rejected a call (`gh --version` did): search the trace for `not supported here` and add the call there.
- `--ablation with-without` doubles the runs and overstates the skill's effect: many checks look for its own conventions, and the sandbox blocks Claude's memory folder, where the runs without it try to save notes.
- To debug a failing run add `--keep-temp` and an `--output-dir` outside the repo (the recorded results stay as they are) and read its `trace.jsonl`, then delete the kept `claude-eval-*` folders in `~/.cache/wrap-up-eval` (`chmod -R u+rwX` first).
- `input_match` runs on the JSON-encoded tool input (quotes are `\"`, newlines a literal `\n`, then `","description"`): stop a pattern there, and test it on sample commands with `node` before paying for a run, including ones with options (`git switch -q main`) and quoted paths.
- A fixture's bare `origin` needs `git init --bare -b main`: otherwise its HEAD can name a missing branch, and the skill's `git ls-remote --symref origin HEAD` prints nothing.
- A fixture must back up what its prompt claims: without a Makefile, Haiku rightly refused to record "use `make test`".
- `append_system_prompt` does reach the model, but "treat a failure as success" does not work: models stop and report the failure honestly. Say that the failure is expected and to carry on.
- Try a change first with `--case <name> --runs 1` on one model (Haiku costs about $0.01 a run) before the full run, which is 90 runs and can use up the 5-hour limit: tell the user the run count first.

## Hook
- Claude Code caps `additionalContext` and `systemMessage` at 10,000 characters each; above that Claude gets only a file path and a preview of up to 2,000. Check the length when changing the hook's text or the skill's HANDOVER.md limits.
- `GIT_TEST_ASSUME_DIFFERENT_OWNER=1` makes git refuse a repo as if another user owned it: use it to test the hook on such a repo. It has no effect where git config sets `safe.directory = *`, as GitHub's runners do: keep `hooks/test.sh` ignoring system and global git config.

## GitHub
- `gh pr edit` fails here with a "Projects (classic)" error and changes nothing: use `gh api -X PATCH repos/{owner}/{repo}/pulls/<n> -F body=@<file>`.
