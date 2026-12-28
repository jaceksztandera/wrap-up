# Evals

Which evals to run after a change, and the rules for `SKILL.md`, are in the root `CLAUDE.md`.

- Run evals with `evals/run.sh`. It keeps the temp folder outside `/tmp`, which the eval sandbox makes read-only, so commits, pushes and switches are real: grade them from `.git/logs`. It also puts the fake `evals/gh` on the `PATH`: grade PRs from `.git/prs.json`.
- Still read-only in the sandbox: `.git/config` (git can't start tracking a new remote branch) and a linked worktree's git metadata (no commit from there). Grade those by the command tried; to see such a commit work, run the case's `fixture.sh` and the skill's git commands in a throwaway repo (free).
- An `llm` grader with `focus: trace` saves the session log (session IDs, account usage) into the results, and its judge sees only the first and last 12 messages: use `tool_used` or `tool_order`.
- Read the trace before blaming the model for a miss: most were our own pattern, fixture or sandbox. Without `--keep-temp` the trace is gone.
- The eval refuses some Bash commands outright, mostly ones that write to `.git/info/exclude`: list them with `jq 'select(.type=="result").permission_denials'` on the trace before judging what the model did.
- Three runs can miss an intermittent bug (one showed up in 2 of 8): run a suspect case 8 times, before and after the fix.
- Passing runs do not prove a `SKILL.md` fix: 17 of 17 passed while Haiku dropped the new part of a command in 6 of 9 worktree runs. List each run's commands from its `trace.jsonl` before calling it fixed.
- A run that says `gh` is missing means the fake `evals/gh` rejected a call (`gh --version` did): search the trace for `not supported here` and add the call there. Its `gh pr checks` always answers "pass": testing what the skill does with pending checks needs a change there.
- Probed on 2026-12-29 without a case in the suite, 3 of 3 on Sonnet each: the 20,000-character task, no waiting for pending checks, the docs-branch question coming back when notes don't fit.
- `--ablation with-without` doubles the runs and overstates the skill's effect: many checks look for its own conventions, and the sandbox blocks Claude's memory folder, where the runs without it try to save notes.
- To debug a failing run add `--keep-temp` and an `--output-dir` outside the repo, and save the output: it names each run's kept `claude-eval-*` folder in `~/.cache/wrap-up-eval`. With `-j` the lines interleave: a run's `kept temp:` line comes before its score line, not after. The final message is `jq -r 'select(.type=="result").result' <folder>/out/trace.jsonl`; the prompt is only under `<folder>/config/projects/`. Delete the folders afterwards (`chmod -R u+rwX` first), in a separate command once every failure is explained: a failed run deleted unread could not be explained later.
- Never run git inside a kept folder, the model wrote its config: `chmod 700` the folder and its `sealed/`, copy the repo's `.git/objects`, `refs` and `packed-refs` into a fresh bare repo and read that. This also checks outcomes that can be in either of two places (`HANDOVER.md` or a PR), which one `regex` grader can't.
- `on-main` must start without a HANDOVER.md: it is the only hold-mode case that tests creating one. Put old items in `second-wrap-up`.
- In a `regex` grader with the `m` flag `^` matches at every line: start a "nowhere in the file" check with `(?<![\s\S])`, or it passes from a later line.
- A "text must not be there" grader matches the whole unwanted item, not one word from it: Opus rightly mentioned the word in a warning and 2 of 3 good runs failed. A word also matches quoted code (`split` in `"".split(",")`), and a command named in a fixture's note (`git add -A`) sets off the check that forbids it.
- To check an edge case without adding it to the suite, copy a case to `evals-probe/`, run `evals/run.sh --eval-dir evals-probe --case <name>` before and after the fix, then delete the folder. Write only the graders the probe needs instead of copying all and removing some, and keep `rm` out of commands that do other work: the user refused such a bundle as too risky.
- Give probe cases names of their own: `--case on-main` also ran the `on-main` below `evals-probe/`.
- To run without the plugin, put the cases in `evals-probe/<arm>/evals/` with symlinks to `evals/run.sh` and `evals/gh`, and start that `run.sh`: it finds no plugin there, so no second arm is paid for.
- A probe that ends at the skill's question does not test what happens after a yes (untracking HANDOVER.md erased notes, 8 passing runs missed it): add a case whose prompt already gives the answer, and try risky git steps in a throwaway repo.
- A "detail is kept" grader accepts it anywhere in the item: Opus rightly kept one in a short title and failed a check that looked only after the `|`.
- Models write files with the `Write` tool or with Bash (`cat >`, `tee`): a "must not write this file" check needs a grader for each.
- `input_match` runs on the JSON-encoded tool input (quotes are `\"`, newlines a literal `\n`, then `","description"`): stop a pattern there, and test it on sample commands with `node` before paying for a run, including ones with options (`git switch -q main`) and quoted paths.
- A fixture's bare `origin` needs `git init --bare -b main`: otherwise its HEAD can name a missing branch, and the skill's `git ls-remote --symref origin HEAD` prints nothing.
- A fixture must back up what its prompt claims: without a Makefile, Haiku rightly refused to record "use `make test`".
- `append_system_prompt` does reach the model, but "treat a failure as success" does not work: models stop and report the failure honestly. Say that the failure is expected and to carry on.
