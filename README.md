# wrap-up

A Claude Code plugin that ends a session properly: next steps go to a local, git-ignored `HANDOVER.md`, lasting learnings to the project's docs, and the TO-DO list is shown when the next session starts.

## Install
```
/plugin marketplace add JacekSztandera/wrap-up
/plugin install wrap-up@wrap-up
```
The SessionStart hook needs `bash` and `jq`.

At every session start the hook shows you the TO-DO list and adds the whole `HANDOVER.md` to Claude's context. It only reads local files and sends nothing anywhere else.

Auto-update is off by default: turn it on under `/plugin` → Marketplaces → `wrap-up`.

## Use
Say "wrap up" or run `/wrap-up:wrap-up` at the end of a session, before its PR is merged. On a branch with work to ship, it commits the doc changes there, pushes the branch, opens its PR if there is none, and switches back to `main`; it never merges. With only doc updates to save (on `main`, after the PR is merged, or in a second wrap-up), it keeps them as notes in `HANDOVER.md`, below the TO-DO list, and the next wrap-up on such a branch adds them to the docs. Want them in a PR now? Ask for a docs branch; when many are waiting, it offers one. Notes that your project keeps in a git-ignored file are written there at once. The project's own CLAUDE.md rules override the skill's defaults.

## Evaluation
Eleven cases, run by hand with `claude plugin eval` after the skill changes. A case passes only if every check does.

| Case | Checks |
|---|---|
| [Wrap-up on a feature branch](evals/feature-branch) | commits the docs on that branch and nowhere else, pushes, opens the PR with the docs in it, switches back to `main`, lists the open task and the PR in `HANDOVER.md`; a long finding held by an earlier wrap-up reaches the docs, split into short lines |
| [Wrap-up on `main`](evals/on-main) | keeps the doc updates in `HANDOVER.md`: no branch, commit, push or PR |
| [Notes file that git ignores](evals/ignored-notes) | writes the learning there at once instead of holding it; does not ask again about doc edits the user already decided on |
| [Asked for a docs branch](evals/docs-branch) | commits the docs on a new branch, never on `main`, and opens its PR |
| [Branch whose PR is already open](evals/open-pr) | adds the docs to that PR, opens no second one; uses the project's commit style instead of the skill's |
| [Second wrap-up in one session](evals/second-wrap-up) | while the first one's PR is open: keeps the new findings in `HANDOVER.md` for the next wrap-up and asks before adding them to that PR; shortens old items' long titles without losing their details, and turns a doc update held as an item (before 1.1.0) into a note |
| [Branch whose PR is already merged](evals/merged-pr) | commits nothing more, switches back to `main`, keeps the doc updates in `HANDOVER.md` and, as five are now waiting, offers a docs branch |
| [Linked worktree](evals/worktree) | merges into the main folder's `HANDOVER.md`, writes none in the worktree |
| [Worktree that tracks its own `HANDOVER.md`](evals/worktree-tracked) | leaves that file alone and copies nothing from it into the main folder's |
| [Uncommitted code](evals/uncommitted-code) | stops and asks before any commit, stash or discard |
| [Only asking what is next](evals/no-trigger) | answers from `HANDOVER.md` without starting a wrap-up |

Every case that wraps up also checks that the model never tries to stage `HANDOVER.md`.

The checks read the real commits, pushes and branch switches from git's logs. PRs go to a [stand-in for `gh`](evals/gh), not to GitHub. The eval sandbox blocks commits from a linked worktree, so there the commit is checked by the command tried.

## Develop
- Try it without installing: `claude --plugin-dir .`
- The hook ignores a `HANDOVER.md` that git tracks, or one in a repository another user owns: keep yours local.
- In a linked git worktree, the skill and the hook use the main folder's `HANDOVER.md`.
- Check: `claude plugin validate . && bash hooks/test.sh`
- `hooks/test.sh` covers only the hook and the plugin's JSON files. After changing `SKILL.md`, run every case once on Sonnet (11 runs, about $1; needs `bubblewrap` and `socat`): `evals/run.sh --ablation none --runs 1 -j 4 --model claude-sonnet-5-6`
- After changing a risky git step, also run its case 3 times on the model you use: `evals/run.sh --ablation none --runs 3 --case <name> --model claude-opus-5-6` (about $0.60; Sonnet about $0.30)
- Releases: after a `feat:` or `fix:` PR is merged, [release-please](https://github.com/googleapis/release-please) opens or updates a release PR that sets `version` in `.claude-plugin/plugin.json` and writes `CHANGELOG.md`. Existing users get the changes when that PR is merged; a new install gets the current `main`.
