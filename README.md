# wrap-up

A Claude Code plugin that ends a session properly: next steps go to a local, git-ignored `HANDOVER.md`, lasting learnings to the project's docs, and the TO-DO list is shown when the next session starts.

## Install
```
/plugin marketplace add JacekSztandera/wrap-up
/plugin install wrap-up@wrap-up
```
The SessionStart hook needs `bash` and `jq`.

Auto-update is off by default: turn it on under `/plugin` → Marketplaces → `wrap-up`.

## Use
Say "wrap up" or run `/wrap-up:wrap-up` at the end of a session, before its PR is merged. The project's own CLAUDE.md rules override the skill's defaults.

## Develop
- Try it without installing: `claude --plugin-dir .`
- The hook ignores a `HANDOVER.md` that git tracks: keep yours local.
- Check: `claude plugin validate . && bash hooks/test.sh`
- `hooks/test.sh` covers only the hook, not the skill: after changing `SKILL.md`, try it on a real session.
- Leave `version` out of `.claude-plugin/plugin.json`: users then get every commit on `main`; setting it pins them until it is bumped.
