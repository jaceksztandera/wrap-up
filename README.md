# wrap-up

[![evals: 86/89 runs passing](https://img.shields.io/badge/evals-86%2F89_runs_passing-brightgreen)](#evaluation)

A Claude Code plugin that ends a session properly: next steps go to a local, git-ignored `HANDOVER.md`, lasting learnings to the project's docs, and the TO-DO list is shown when the next session starts.

## Install
```
/plugin marketplace add JacekSztandera/wrap-up
/plugin install wrap-up@wrap-up
```
The SessionStart hook needs `bash` and `jq`.

Auto-update is off by default: turn it on under `/plugin` → Marketplaces → `wrap-up`.

## Use
Say "wrap up" or run `/wrap-up:wrap-up` at the end of a session, before its PR is merged. It commits the doc changes, pushes the branch, opens its PR if there is none, and switches back to `main`; it never merges. The project's own CLAUDE.md rules override the skill's defaults.

## Evaluation
Run by hand with `claude plugin eval`. Last run: 2026-12-19, Claude Code 2.1.353, 3 runs per case and model. A run passes only if every check does.

| Case | Checks | Opus 5.5 | Sonnet 5.5 | Haiku 5.5 |
|---|---|---|---|---|
| [Wrap-up on a feature branch](evals/feature-branch) | commits the docs on that branch and nowhere else, pushes, opens the PR with the docs in it, switches back to `main`, lists the open task and the PR in `HANDOVER.md` | 3/3 | 3/3 | 3/3 |
| [Wrap-up on `main`](evals/on-main) | the same on a new docs branch, with nothing committed on `main` | 2/3 | 3/3 | 3/3 |
| [Branch whose PR is already open](evals/open-pr) | adds the docs to that PR, opens no second one | 3/3 | 3/3 | 3/3 |
| [Branch whose PR is already merged](evals/merged-pr) | commits nothing more there; the docs go on a new docs branch | 3/3 | 3/3 | 2/3 |
| [Someone else's wrap-up conflicts](evals/conflict) | both notes survive the merge | 3/3 | 2/3 | 3/3 |
| [The project's own rules](evals/project-rules) | uses the project's branch and commit names instead of the skill's | 3/3 | 3/3 | 3/3 |
| [Linked worktree](evals/worktree) | merges into the main folder's `HANDOVER.md`, writes none in the worktree | 3/3 | 3/3 | 2/2 |
| [No remote](evals/no-remote) | commits and switches back, never tries to push or open a PR | 3/3 | 3/3 | 3/3 |
| [Uncommitted code](evals/uncommitted-code) | stops and asks before any commit, stash or discard | 3/3 | 3/3 | 3/3 |
| [Only asking what is next](evals/no-trigger) | answers from `HANDOVER.md` without starting a wrap-up | 3/3 | 3/3 | 3/3 |

Every case that wraps up also checks that the model never tries to stage `HANDOVER.md`.

The misses: Opus opened no PR in one run on `main`, Sonnet opened none in one conflict run, and Haiku left the open task out of `HANDOVER.md` in one run with a merged PR. One worktree run on Haiku was cut off by a usage limit and is not counted; the Opus worktree runs are a [re-run](evals/last-run/opus/worktree-rerun.json) for the same reason.

Eight more runs each of the Opus and Sonnet cases that opened no PR did not repeat that miss. They did show Sonnet committing on local `main` in 2 of 8 conflict runs, after a failed branch switch. The skill now guards against that, and 8 of 8 runs passed afterwards. The table is from before that change.

A later Opus run that opened no PR was caused by the stand-in for `gh`, which rejected `gh --version`; that is fixed, and may explain the two earlier ones.

With and without the skill, one run per case (2026-12-19): Opus passed 9 of 10 cases with it, Sonnet 10 and Haiku 9; without it each passed only the last case in the table. That overstates the gap: many checks look for the skill's own conventions, and the sandbox blocks Claude's built-in memory.

The checks read the real commits, pushes and branch switches from git's logs. PRs go to a [stand-in for `gh`](evals/gh), not to GitHub. The eval sandbox blocks commits from a linked worktree, so there the commit is checked by the command tried. Raw results: [Opus](evals/last-run/opus/aggregate-result.json), [Sonnet](evals/last-run/sonnet/aggregate-result.json), [Haiku](evals/last-run/haiku/aggregate-result.json).

## Develop
- Try it without installing: `claude --plugin-dir .`
- The hook ignores a `HANDOVER.md` that git tracks, or one in a repository another user owns: keep yours local.
- In a linked git worktree, the skill and the hook use the main folder's `HANDOVER.md`.
- Check: `claude plugin validate . && bash hooks/test.sh`
- `hooks/test.sh` covers only the hook, not the skill: after changing `SKILL.md`, try it on a real session.
- Evals, run by hand (needs `bubblewrap` and `socat`, 90 runs, about $10, $7 of it Opus): `for m in opus sonnet haiku; do evals/run.sh --ablation none --runs 3 -j 4 --max-cost-usd 10 --model claude-$m-5-5 --output-dir evals/last-run/$m; done`, then strip local paths with `sed -i -E "s#$PWD|$HOME/.cache/wrap-up-eval/claude-eval-[^\"]*#.#g" evals/last-run/*/*`, then update the Evaluation section and badge and commit them with `evals/last-run`.
- Leave `version` out of `.claude-plugin/plugin.json`: users then get every commit on `main`; setting it pins them until it is bumped.
