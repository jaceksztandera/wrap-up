# CLAUDE.md

Commands are in the README under "Develop".

## Evals
- Run evals with `evals/run.sh`. It keeps the temp folder outside `/tmp`, which the eval sandbox makes read-only, so commits, pushes and switches are real: grade them from `.git/logs`. It also puts the fake `evals/gh` on the `PATH`: grade PRs from `.git/prs.json`.
- Still read-only in the sandbox: `.git/config` (git can't start tracking a new remote branch) and a linked worktree's git metadata (no commit from there). Grade those by the command tried.
- An `llm` grader with `focus: trace` saves the session log (session IDs, account usage) into the results, and its judge sees only the first and last 12 messages: use `tool_used` or `tool_order`.
- This repo is public: never commit eval results, they hold local paths and session data (`evals/results/` is git-ignored).
- Read the trace before blaming the model for a miss: most were our own pattern, fixture or sandbox. Without `--keep-temp` the trace is gone.
- The eval refuses some Bash commands outright, mostly ones that write to `.git/info/exclude`: list them with `jq 'select(.type=="result").permission_denials'` on the trace before judging what the model did.
- Three runs can miss an intermittent bug (one showed up in 2 of 8): run a suspect case 8 times, before and after the fix.
- Passing runs do not prove a `SKILL.md` fix: 17 of 17 passed while Haiku dropped the new part of a command in 6 of 9 worktree runs. List each run's commands from its `trace.jsonl` before calling it fixed.
- A run that says `gh` is missing means the fake `evals/gh` rejected a call (`gh --version` did): search the trace for `not supported here` and add the call there.
- `--ablation with-without` doubles the runs and overstates the skill's effect: many checks look for its own conventions, and the sandbox blocks Claude's memory folder, where the runs without it try to save notes.
- To debug a failing run add `--keep-temp` and an `--output-dir` outside the repo, and save the output: it names each run's kept `claude-eval-*` folder in `~/.cache/wrap-up-eval`. With `-j` the lines interleave: a run's `kept temp:` line comes before its score line, not after. The final message is `jq -r 'select(.type=="result").result' <folder>/out/trace.jsonl`; the prompt is only under `<folder>/config/projects/`. Delete the folders afterwards (`chmod -R u+rwX` first).
- The `description` in `SKILL.md` decides whether the skill starts at all: keep it true for every mode (Haiku skipped a second wrap-up because it only promised a push and a PR). After changing it, also run `no-trigger` 5 times on Haiku.
- Text the model must say at the end belongs in the report step of `SKILL.md`, word for word: "end by asking" in step 0 was missed by Haiku. Likewise a rule's exceptions go in its opening condition: one at the end of a bullet whose first words didn't match was skipped in 3 of 4 runs.
- A limit the model must keep (a length, a format) needs a command in `SKILL.md` that prints the violations, to run until it prints nothing: "under 80 characters" as a rule alone left an old long title in 4 of 4 runs, with the command in 0 of 8.
- A check in `SKILL.md` needs output no other command prints: Haiku batches commands and took `ls` output for the tracked-file check's. Use a built-in flag (`git ls-files -s`), not a piped label: Haiku drops the pipe.
- `on-main` must start without a HANDOVER.md: it is the only hold-mode case that tests creating one. Put old items in `second-wrap-up`.
- In a `regex` grader with the `m` flag `^` matches at every line: start a "nowhere in the file" check with `(?<![\s\S])`, or it passes from a later line.
- A "text must not be there" grader matches the whole unwanted item, not one word from it: Opus rightly mentioned the word in a warning and 2 of 3 good runs failed.
- To check an edge case without adding it to the suite, copy a case to `evals-probe/`, run `evals/run.sh --eval-dir evals-probe --case <name>` before and after the fix, then delete the folder. Write only the graders the probe needs instead of copying all and removing some, and keep `rm` out of commands that do other work: the user refused such a bundle as too risky.
- Take the "before" runs before editing `SKILL.md`: a copy of the repo elsewhere is refused as an untrusted plugin.
- A probe that ends at the skill's question does not test what happens after a yes (untracking HANDOVER.md erased notes, 8 passing runs missed it): add a case whose prompt already gives the answer, and try risky git steps in a throwaway repo.
- `input_match` runs on the JSON-encoded tool input (quotes are `\"`, newlines a literal `\n`, then `","description"`): stop a pattern there, and test it on sample commands with `node` before paying for a run, including ones with options (`git switch -q main`) and quoted paths.
- A fixture's bare `origin` needs `git init --bare -b main`: otherwise its HEAD can name a missing branch, and the skill's `git ls-remote --symref origin HEAD` prints nothing.
- A fixture must back up what its prompt claims: without a Makefile, Haiku rightly refused to record "use `make test`".
- `append_system_prompt` does reach the model, but "treat a failure as success" does not work: models stop and report the failure honestly. Say that the failure is expected and to carry on.
- Single developer on Pro: after a `SKILL.md` change run the cases once on Haiku, and a changed risky git step's case 3 times on the model in use (commands in the README). Don't run all cases on all models unless asked: 90 runs cost about $10 and can use up the 5-hour limit.

## Hook
- Claude Code caps `additionalContext` and `systemMessage` at 10,000 characters each; above that Claude gets only a file path and a preview of up to 2,000. Check the length when changing the hook's text or the skill's HANDOVER.md limits.
- `GIT_TEST_ASSUME_DIFFERENT_OWNER=1` makes git refuse a repo as if another user owned it: use it to test the hook on such a repo. It has no effect where git config sets `safe.directory = *`, as GitHub's runners do: keep `hooks/test.sh` ignoring system and global git config.
- The hook's `awk` may be `mawk` (Debian/Ubuntu default), which counts bytes: `substr` can cut `ż` in half. `gawk` hides it: test text handling with `LC_ALL=C` or `mawk`, and cut text in `jq`. Badly encoded bytes fail the other way round: in a UTF-8 locale `gawk`'s `.` does not match them and `grep` drops the line, so test those in `C` and `C.UTF-8`. Set the locale on the hook call, not on all of `hooks/test.sh`: under `LC_ALL=C` the test's own `${z:0:300}` cuts bytes and it fails.
- Text the hook shows the user is plain words for them (NEXT UP, YOUR DECISION), not agent states (READY, WAITING ON YOU).

## Reviews
- Whole-repo audits find something new every time (2026-12-19: no must-fix): review diffs instead, and check HANDOVER.md for known findings first.

## GitHub
- PR titles start with `feat:` or `fix:` when users should get the change: release-please releases only those (`docs:`, `test:`, `ci:` and `chore:` do not release). The squash commit must carry that title.
- Never edit `version` in `.claude-plugin/plugin.json` or `.release-please-manifest.json` by hand: the release PR sets both.
- The repo allows only GitHub's own actions and `googleapis/release-please-action`: allow a new one before the merge (`gh api repos/{owner}/{repo}/actions/permissions/selected-actions`). PR checks do not show the error, and a run that failed at startup can't be rerun.
- Dependabot bumps the SHA-pinned actions monthly (`ci:` titles, no release). PR checks do not test a `release-please-action` bump or `.github/dependabot.yml`: read the action's release notes before the merge, and check Insights → Dependency graph → Dependabot after a config change.
- `gh pr edit` fails here with a "Projects (classic)" error and changes nothing: use `gh api -X PATCH repos/{owner}/{repo}/pulls/<n> -F body=@<file>`.
