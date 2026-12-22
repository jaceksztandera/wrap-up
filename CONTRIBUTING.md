# Contributing

- How to try and check a change: [Develop](README.md#develop) in the README. Run `claude plugin validate . && bash hooks/test.sh` before you open a PR.
- Start the PR title with `feat:` or `fix:` when users should get the change, otherwise with `docs:`, `test:`, `ci:` or `chore:`.
- Do not edit `version` in `.claude-plugin/plugin.json` or `.release-please-manifest.json`: the release PR sets both.
- Never commit eval results: they hold local paths and session data.
