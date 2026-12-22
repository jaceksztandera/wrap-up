# Contributing

- Before you open a PR, run the checks in [Develop](README.md#develop) in the README.
- Start the PR title with `feat:` or `fix:` when users should get the change, otherwise with `docs:`, `test:`, `ci:` or `chore:`.
- Do not edit `version` in `.claude-plugin/plugin.json` or `.release-please-manifest.json`: the release PR sets both.
- Never commit eval results: they hold local paths and session data.
