---
name: wrap-up
description: End-of-session wrap-up. Use when the user says "wrap up", "wrap-up", "/wrap-up" or asks to save this session's findings for next time. Records findings and next steps in HANDOVER.md and reviews CLAUDE.md.
---

# Wrap up the session

Goal: the next session starts from HANDOVER.md's TO-DO list and loses nothing learned in this one. If the session has an open PR, run this **before it is merged**, so the doc learnings ride in that PR.

**The project's own rules win.** Where CLAUDE.md (or CONTRIBUTING) says how to branch, name commits, merge or place docs, follow it instead of the defaults below. Two rules hold even against them: **never commit on `<default>`**, and never merge a PR unless the user asks or has written explicit permission for it in their CLAUDE.md. Never delete a remote branch unless the user asks.

Below, `<default>` is the default branch: `git symbolic-ref --short refs/remotes/origin/HEAD` without `origin/`, else whichever of `main`/`master` exists. PR commands use `gh`; on another host use its CLI. Not a git repository: skip steps 0 and 5 and every git check.

0. **Find where the docs go.**
   - `git status -sb`: anything uncommitted that is not a doc, or commits not pushed (`ahead N`)? Stop and ask: commit/push, stash or discard.
   - Feature branch with an open PR (`gh pr view --json state,number`): **PR mode**. Stay on it; the docs go into that PR.
   - Feature branch with no PR, or no way to check: **branch mode**. Stay on it and commit the docs there.
   - On `<default>`, or the branch's PR is merged/closed: **docs branch mode**. Switch to the docs branch now, before editing any doc.
   - **Docs branch**: `docs/wrap-up-<today>`, shared by every wrap-up that day, from any user. `git fetch --prune` (if there is a remote). It exists locally or on `origin`: `git switch` to it, `git pull --ff-only origin docs/wrap-up-<today>` if it is on `origin` (it may have been deleted there after a merge), then `git merge origin/<default>` (no remote: `<default>`). It doesn't exist: `git switch <default>`, `git pull --ff-only` (if it has a remote), `git switch -c docs/wrap-up-<today>`.
   - **Conflicts** (from that merge or any later one): combine the notes so both survive. Where they disagree, or the choice isn't obvious, show the user both versions and let them decide; don't pick.
   - CLAUDE.md changes on another unmerged branch are not here: don't add them again; name that branch or PR in HANDOVER.md.
1. **Collect** from this conversation: what was done (branch, commit, PR number and state), what was found but not fixed, what was verified and how, and anything left half-done (uncommitted changes, leftover test data, running servers or background tasks).
2. **HANDOVER.md** (repo root, local-only). In a linked worktree (at its root, `git rev-parse --git-dir` and `--git-common-dir` differ) use the one in the main folder, the first path in `git worktree list`: a worktree's own file is deleted with it. If the worktree has its own, merge it into the main folder's and delete it. If missing and there is something to hand over, create it: a `# HANDOVER` title, one header line, then `## TO-DO (priority order)` with a numbered list. Keep that heading and the `1.` numbering at the start of the line: the plugin's SessionStart hook reads them. In git, make sure it is ignored: if `git check-ignore -q HANDOVER.md` fails and the file isn't tracked, append `HANDOVER.md` to the file `git rev-parse --git-path info/exclude` prints.
   - Remove TO-DO items that are fully done and merged. An item finished by an open PR becomes one line "done in #n (merge pending)"; the next wrap-up removes it once the PR is merged.
   - Every item is one line in exactly this format, highest priority first:
     `1. [must|should|nice] what to do, starting with a verb | file:line | fix | test to write first`
     Use `-` for a field that does not apply, and add ` | waiting on user` when it needs their decision. Never put a space before a `|` inside a field: the shown title is cut there. No sub-bullets, no other sections.
   - Limits: at most 20 items, each at most 300 characters, the whole file under 4,000 characters (`wc -m`; the hook sends Claude the list twice and is cut off at 10,000). Over the limit: merge duplicates and drop `nice` items first, and tell the user what you dropped.
   - Drop notes that are no longer actionable.
   - Update the header line: date, current version and whether it is deployed (if the project has those), open PRs, the session's PR as "ready to merge" only if its checks pass. Write state facts **last, from commands, not memory**. Mention anything uncommitted, leftover test data, a running server. Leave out what the user already knows or handles, and follow-ups they declined.
   - If nothing is left to do: delete HANDOVER.md, and its pointer line in CLAUDE.md if there is one.
3. **CLAUDE.md learnings (always, never skip)**: go through the session for anything that cost a retry or a wrong turn, or that the next session would otherwise rediscover: tool/CLI quirks, environment gotchas, conventions the user set or corrected, rules a CI check enforces. For each, add one short line to the CLAUDE.md that covers it (root, or the folder's own), or sharpen the line already there; delete lines it proves wrong. Only lasting facts: session-specific notes go to HANDOVER.md. No CLAUDE.md yet: create a short one only if something qualifies. Name what you added in the report, or say why nothing qualified.
4. **Other docs**: put lasting facts learned this session where the project already keeps that kind (commands in the README, decisions in its decision log, operations in its runbook or skill), each in one place. Don't start new doc files. Delete lines that are no longer true.
5. **Review, then commit the docs** (skip if no tracked file changed). First reread the doc diff (in docs branch mode `git diff origin/<default>`, which includes other people's notes): merge duplicates, drop lines that are now false, and ask the user about contradictions. Add only the doc files by name; message `docs: wrap-up learnings`, or the project's commit style. HANDOVER.md stays out.
   - PR mode: commit, check the PR is still open, push. If it was merged meanwhile, `git stash` (or take the commit with `git cherry-pick`) and use docs branch mode instead. Then `git switch <default>`, `git pull --ff-only`.
   - Branch mode: commit; push only if the branch already has an upstream. Stay on the branch.
   - Docs branch mode: commit, `git push -u origin docs/wrap-up-<today>`. Push rejected: `git pull --no-rebase`, resolve as in step 0, push again. No open PR for the branch (`gh pr list --state open --head docs/wrap-up-<today>`): open one. No remote: leave the commit on the branch and tell the user. Then `git switch <default>`.
   - End with `git status --short` empty; report anything that isn't.
6. **Report** in a few lines: what changed in each file, the **full** TO-DO list as it now stands (every item, one line each: the user reads it here, not in the file), where the docs were committed, what was combined with others' notes, anything left running. Mark items waiting on the user's decision. In PR mode, say that code pushed after this needs a re-run before merging.
