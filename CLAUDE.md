# CLAUDE.md

Commands are in the README under "Develop".

## SKILL.md and evals
- Before running, grading or editing evals, read `evals/CLAUDE.md`. Run them only with `evals/run.sh`.
- This repo is public: never commit eval results, they hold local paths and session data (`evals/results/` is git-ignored).
- The `description` in `SKILL.md` decides whether the skill starts at all: keep it true for every mode (Haiku skipped a second wrap-up because it only promised a push and a PR). After changing it, also run `no-trigger` 5 times on Sonnet.
- Text the model must say at the end belongs in the report step of `SKILL.md`, word for word: "end by asking" in step 0 was missed by Haiku. Likewise a rule's exceptions go in its opening condition: one at the end of a bullet whose first words didn't match was skipped in 3 of 4 runs.
- A limit the model must keep (a length, a format) needs a command in `SKILL.md` that prints the violations, to run until it prints nothing: "under 80 characters" as a rule alone left an old long title in 4 of 4 runs, with the command in 0 of 8.
- Leave held notes out of such a check: the "(in #n, merge pending)" mark pushes a long one over the limit, and the model then rewrites its only copy.
- A check in `SKILL.md` needs output no other command prints: Haiku batches commands and took `ls` output for the tracked-file check's. Use a built-in flag (`git ls-files -s`), not a piped label: Haiku drops the pipe.
- Keep the uncommitted-code stop and the local-only `HANDOVER.md` rules when shortening `SKILL.md`: a plain prompt without the skill (Sonnet) committed the user's unfinished code in 3 of 3 runs and pushed `HANDOVER.md` in 9 of 12.
- Take the "before" runs before editing `SKILL.md`: a copy of the repo elsewhere is refused as an untrusted plugin.
- Single developer on Pro: after a `SKILL.md` change run the cases once on Sonnet (the skill is written for Sonnet and Opus, not Haiku), and a changed risky git step's case 3 times on the model in use (commands in the README).
- Don't run all cases 3 times on all three models unless asked: 99 runs cost about $10 and can use up the 5-hour limit.

## Hook
- Claude Code caps `additionalContext` and `systemMessage` at 10,000 characters each; above that Claude gets only a file path and a preview of up to 2,000. Check the length when changing the hook's text or the skill's HANDOVER.md limits.
- `GIT_TEST_ASSUME_DIFFERENT_OWNER=1` makes git refuse a repo as if another user owned it: use it to test the hook on such a repo. It has no effect where git config sets `safe.directory = *`, as GitHub's runners do: keep `hooks/test.sh` ignoring system and global git config.
- The hook's `awk` may be `mawk` (Debian/Ubuntu default), which counts bytes: `substr` can cut `ż` in half. `gawk` hides it: test text handling with `LC_ALL=C` or `mawk`, and cut text in `jq`.
- Badly encoded bytes fail the other way round: in a UTF-8 locale `gawk`'s `.` does not match them and `grep` drops the line, so test those in `C` and `C.UTF-8`.
- Set the locale on the hook call, not on all of `hooks/test.sh`: under `LC_ALL=C` the test's own `${z:0:300}` cuts bytes and it fails.
- macOS `tr` and `sed` are known to stop on badly encoded bytes: keep `LC_ALL=C` over the hook's whole text chain. The Linux tools accept them, so no test here or in CI shows it when it is missing.
- The hook and step 2 of `SKILL.md` each work out which folder holds `HANDOVER.md` (linked worktree, submodule): change both together, or the skill saves the list where the hook does not look.
- Text the hook shows the user is plain words for them (NEXT UP, YOUR DECISION), not agent states (READY, WAITING ON YOU).

## Reviews
- Whole-repo audits find something new every time (2026-12-19 and 2026-12-21: no must-fix): review diffs instead, and check HANDOVER.md for known findings first.
- Both CLAUDE.md files were audited on 2026-12-29 (README check commands and GitHub settings matched): don't re-audit, only fix lines a change made wrong.

## GitHub
- PR titles start with `feat:` or `fix:` when users should get the change: release-please releases only those (`docs:`, `test:`, `ci:` and `chore:` do not release). The squash commit must carry that title.
- Never edit `version` in `.claude-plugin/plugin.json` or `.release-please-manifest.json` by hand: the release PR sets both.
- The repo allows only GitHub's own actions and `googleapis/release-please-action`: allow a new one before the merge (`gh api repos/{owner}/{repo}/actions/permissions/selected-actions`). PR checks do not show the error, and a run that failed at startup can't be rerun.
- The `test` run on release-please's PR waits until the user clicks "Approve workflows to run": making `test` required on `main` would only delay a release, not block it.
- Dependabot bumps the SHA-pinned actions monthly (`ci:` titles, no release). PR checks do not test a `release-please-action` bump or `.github/dependabot.yml`: read the action's release notes before the merge, and check Insights → Dependency graph → Dependabot after a config change.
- `gh pr edit` fails here with a "Projects (classic)" error and changes nothing: use `gh api -X PATCH repos/{owner}/{repo}/pulls/<n> -F body=@<file>`.
- Right after a push `gh pr checks` can exit 1 with "no checks reported": wait a few seconds and ask again.
- Settings reviewed 2026-12-22, don't re-audit: release immutability is on, so a published release's tag and files can't be changed: fix a bad release with a new one. "Allow GitHub Actions to create and approve pull requests" must stay on for release-please. Dependabot alerts are on but skip SHA-pinned actions.
- Left out on purpose while there is no community: code of conduct, PR template, `ACCESSIBILITY.md`, CodeQL.
- GitHub shows an issue form only once it is on `main`: before the merge, validate it with `jsonschema` against `https://www.schemastore.org/github-issue-forms.json`.
