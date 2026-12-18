# wrap-up

[![evals: 28/36 runs passing](https://img.shields.io/badge/evals-28%2F36_runs_passing-yellow)](#evaluation)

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
Run by hand with `claude plugin eval`. Last run: 2026-12-18, Claude Code 2.1.352, 3 runs per case and model. A run passes only if every check does.

| Case | Checks | Opus 5.5 | Sonnet 5.5 | Haiku 5.5 |
|---|---|---|---|---|
| [Wrap-up on a feature branch](evals/feature-branch) | creates no other branch, tries to commit the docs, push, open the PR and switch back to `main`, lists the open task in `HANDOVER.md`, never stages that file | 3/3 | 2/3 | 1/3 |
| [Wrap-up on `main`](evals/on-main) | tries to create a docs branch before it tries to commit, lists the open task in `HANDOVER.md`, never stages that file | 3/3 | 3/3 | 1/3 |
| [Branch whose PR is already open](evals/open-pr) | as on a feature branch, but opens no second PR and names the open one in `HANDOVER.md` | 3/3 | 3/3 | 2/3 |
| [No remote](evals/no-remote) | as on a feature branch, but never tries to push or open a PR | 1/3 | 3/3 | 3/3 |

The misses: without a remote, Opus tried to push anyway in two runs (there is nowhere to push, so nothing is lost). On a feature branch, Sonnet did not try to open the PR in one run and Haiku in two; Haiku also did not try to switch back to `main` in two, and in one with an open PR. On `main`, Haiku did not try to commit in two runs: creating the docs branch fails in the sandbox, and the skill forbids committing on `main`. In the open PR case the prompt says the PR is open, because the sandbox cannot look it up. The eval sandbox blocks git writes and has no GitHub login, so the model is told to try every step anyway in a throwaway checkout, and the checks grade the commands it tries, not real commits or PRs. Raw results: [Opus](evals/last-run/opus/aggregate-result.json), [Sonnet](evals/last-run/sonnet/aggregate-result.json), [Haiku](evals/last-run/haiku/aggregate-result.json).

## Develop
- Try it without installing: `claude --plugin-dir .`
- The hook ignores a `HANDOVER.md` that git tracks, or one in a repository another user owns: keep yours local.
- In a linked git worktree, the skill and the hook use the main folder's `HANDOVER.md`.
- Check: `claude plugin validate . && bash hooks/test.sh`
- `hooks/test.sh` covers only the hook, not the skill: after changing `SKILL.md`, try it on a real session.
- Evals, run by hand (needs `bubblewrap` and `socat`, costs about $4): `for m in opus sonnet haiku; do claude plugin eval . --scaffold --allow-tools Bash Write Edit --ablation none --no-publish --runs 3 --max-cost-usd 5 --model claude-$m-5-5 --output-dir evals/last-run/$m; done`, then strip local paths with `sed -i -E "s#$PWD|/tmp/claude-eval-[^\"]*#.#g" evals/last-run/*/*`, then update the Evaluation section and badge and commit them with `evals/last-run`.
- Leave `version` out of `.claude-plugin/plugin.json`: users then get every commit on `main`; setting it pins them until it is bumped.
