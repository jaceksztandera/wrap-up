---
name: wrap-up
description: End-of-session wrap-up. Use when the user says "wrap up", "wrap-up", "/wrap-up" or asks to save this session's findings for next time. Records findings and next steps in HANDOVER.md. On a branch with work to ship it also updates CLAUDE.md or AGENTS.md, pushes the branch, opens its PR and returns to the default branch. With only doc learnings to save (on the default branch, after the PR is merged, or for findings that come after a wrap-up in the same session) it keeps them in HANDOVER.md for the next wrap-up, or writes them at once to a notes file that git ignores.
---

# Wrap up the session

The next session starts from HANDOVER.md's TO-DO list and must lose nothing learned in this one. Running this skill is the user's request to push and open the PR: don't ask again.

**Rules that always hold**
- Never commit on `<default>`. Never merge a PR unless the user asks or their CLAUDE.md permits it. Never delete a remote branch unless the user asks.
- Otherwise the project's own rules (CLAUDE.md, CONTRIBUTING) on branches, commit style and where docs go win over the defaults here.
- `<default>` is the name after `refs/heads/` in `git ls-remote --symref origin HEAD`. If that prints nothing, ask, don't guess. No remote: it is whichever of `main`/`master` exists; commit locally, skip fetch, pull, push and PR, and name the branch that holds the commit. Not a git repository: only write HANDOVER.md and the docs.
- PR commands use `gh`; on another host use its CLI.
- `<docs>` is the project's instructions file: CLAUDE.md, or AGENTS.md where the project keeps its instructions there.

## 0. Choose the mode
Check `git status -sb` and `gh pr view --json state,number,headRefOid`. Edit no file in the same command: the PR may be merged already, and undoing the edit can erase the user's own.
- **Stop and ask** (commit, stash or discard) if anything but docs is uncommitted, or `<default>` has unpushed commits.
- **Stop and ask** if the branch's PR is merged or closed and `git log --oneline <headRefOid>..HEAD` prints commits: they are in no PR. List them and offer a new branch with its own PR.
- **Hold mode**: you are on `<default>`, or on a branch with no commits over `origin/<default>`, or its PR is merged or closed, or an earlier wrap-up in this session pushed it and it has no new commits. Never create a branch or PR only for docs unless the user asks. Do steps 1 and 2, saving each learning that step 3 would add as a note in HANDOVER.md. No edit to a doc that git tracks, no commit, push or PR; leave doc edits already in the working tree and list them as leftovers. Then `git switch <default>`, `git pull --ff-only` if you are not there (a linked worktree stays on its branch), and report.
- **Branch mode**, otherwise: do every step on this branch.
- The user asked for a docs branch: from an updated `<default>`, `git switch -c <name>` (theirs, or a short topic name in the project's style, no date), then branch mode. They asked to add the docs to an open PR: switch to its branch, `git pull --ff-only origin <branch>`, then branch mode.

## 1. Collect
From this conversation: what was done, what was found but not fixed, what was verified and how, and leftovers (uncommitted changes, test data, running servers). `<docs>` changes on another unmerged branch: don't add them again, name that branch in HANDOVER.md.

**In every mode**, a learning that the project's rules send to a file git ignores (`git check-ignore <file>` prints it, for example `CLAUDE.local.md` or `local/notes.md`) goes into that file now, not into HANDOVER.md: no branch will ever ship it. In a linked worktree use the main folder's file.

## 2. HANDOVER.md
It is local-only, in the repo root. In a linked worktree use the one in the main folder (the first path in `git worktree list`; if that is inside `.git/modules/`, the path `git -C <it> rev-parse --show-toplevel` prints); if the worktree has its own untracked one, merge it into that and delete it, but leave a tracked one alone and copy nothing from it.
- **Tracked by git?** If `git -C <main folder> ls-files -s ':(icase)HANDOVER.md'` prints anything, stop: don't write, commit or untrack it. Give the findings and TO-DO items in full in the reply, and end with the tracked-file line of step 5.
- Not ignored (`git check-ignore -q HANDOVER.md` fails)? Append `HANDOVER.md` to the file `git rev-parse --git-path info/exclude` prints.
- Content: `# HANDOVER`, one header line (date, version and whether it is deployed, open PRs, leftovers; take these from commands, not memory, and write them last; keep what the user decided about notes and docs, such as `user: notes stay on main`), then `## TO-DO (priority order)` and items numbered 1, 2, 3… without gaps. The SessionStart hook reads that heading and those numbers.
- Held learnings go below the list, under `## Notes for <docs>` (the real file name): one `- ` bullet per fact, in full, no numbers. They are not tasks: never put one in the TO-DO list, and move an old `record in CLAUDE.md:` item here. No other sections; without notes leave this one out.
- Each item is one line, highest priority first:
  `1. [must|should|nice] what to do, starting with a verb | file:line | fix | test to write first`
  "What to do" is all the user sees at session start: a complete phrase under 80 characters, with no space before a `|` inside it. Details go in the fix field. Use `-` for an empty field, and add ` | waiting on user` when it needs their decision.
- Remove items that are done and merged, no longer actionable, or declined. One that an open PR finishes becomes "done in #n (merge pending)". A note that a PR brings keeps its full text and gets "(in #n, merge pending)" added; remove it after the merge, or take the mark off if that PR was closed unmerged.
- At most 20 items of 300 characters, and the file under 4,000 characters (`wc -m`). Over: merge duplicates, then drop `nice` items and say which. Never drop or cut a note, this file is its only copy.
- After the last write run `grep -nE '^[0-9]+\. (.{301}|\[[a-z]+\] ([^|]|[^ ]\|){81})' HANDOVER.md` until it prints nothing. It prints items over 300 characters (shorten them) and titles over 80 (move the details to the fix field).
- Only notes left: keep the empty TO-DO heading above them. Nothing left at all: delete the file, and its pointer line in `<docs>` if there is one.

## 3. Docs
- **`<docs>`, never skip**: add what cost a retry or a wrong turn, or what the next session would rediscover (tool quirks, environment gotchas, conventions the user set, rules CI enforces), and the notes held in HANDOVER.md. One short line each, in the `<docs>` that covers it; sharpen an existing line rather than repeat it, and delete lines proved wrong. Lasting facts only. Create the file only if something qualifies.
- Then run `git add -N <docs>; git diff -U0 HEAD -- <docs> | grep -E '^\+.{301}'` until it prints nothing: it prints added lines over 300 characters. Shorten each, or split it into one line per fact.
- `<docs>` over 20,000 characters (`wc -m`) after your additions, and the user has not decided on it (HANDOVER.md's header line): add one TO-DO item `[should] Decide whether to split <docs> by task | <docs> | every session loads all <n> characters; <parts that only some tasks need> | - | waiting on user`.
- Other lasting facts go where the project already keeps that kind, each in one place. No new doc files.

## 4. Commit, push, open the PR
1. Reread the doc diff: merge duplicates, drop false lines, ask about contradictions.
2. Add only the doc files, by name, never HANDOVER.md: `test "$(git branch --show-current)" != <default> && git add <files> && git commit ...`, in the project's commit style, else `docs: wrap-up learnings`. No doc changed: skip the commit but still push.
3. Check that a PR found in step 0 is still open (merged meanwhile: don't push, hold the learnings as in hold mode). `git push -u origin HEAD`, and open the PR if there is none, with a title and text for the whole branch, not only the docs.
   - Push rejected: `git pull --no-rebase origin <branch>` and push again. In a conflict keep both notes; where they disagree show the user both, don't pick.
   - Only docs pushed to a PR that was already open: don't wait for its checks.
   - The PR can't be opened: give the user the branch name and the error.
4. Put the PR number and state in HANDOVER.md, then `git switch <default>`, `git pull --ff-only` (a linked worktree stays on its branch: say so).
5. Check: the PR is open, `git branch --show-current` prints `<default>`, `git status --short` is empty. Fix what is missing.

## 5. Report
A few lines: what changed in each file, the **full** TO-DO list (every item, one line each, marking those waiting on the user), the PR link, leftovers. If the PR was already open, say that its checks are running (if it has any) and that code pushed after this needs a re-run before merging. Branch mode has no closing question. Otherwise the last line is, word for word, the first of these that applies:
- Git tracks HANDOVER.md: "HANDOVER.md is tracked by git: untrack it on <default> first, and keep a copy, because merging that deletes the file from disk."
- Hold mode (also say that the learnings wait for the next wrap-up on a branch with work to ship), and an earlier wrap-up in this session has an open PR, or one whose state can't be checked (then name its branch): "Keep these findings for the next wrap-up (recommended, already saved), or add them to PR #<n> now?"
- Hold mode, and HANDOVER.md holds more notes than fit, or one that corrects a wrong doc line; or, unless the user already answered this (in this session or in HANDOVER.md's header line; write their answer there), it holds five or more notes not in a PR, or `git status --short` shows doc edits: "There are outstanding doc updates: keep them for the next session (default, nothing is lost), or open a docs branch now?"
