set -e
git init -q -b main
git config user.name eval; git config user.email eval@example.com
printf '# demo\n\n## Develop\n' > README.md
printf 'test:\n\tPYTHONPATH=src pytest\n' > Makefile
printf 'local/\n' > .gitignore
printf '# CLAUDE.md\n\n- Notes on running tests go in `local/notes-testing.md`, not here.\n' > CLAUDE.md
git add README.md Makefile .gitignore CLAUDE.md; git commit -qm init
git init -q --bare -b main .git/origin.git
git remote add origin "$PWD/.git/origin.git"
git push -q -u origin main
mkdir local; printf '# Test notes\n- Python 3.12 is required\n' > local/notes-testing.md
# a doc edit the user already decided about: no question about it again
printf -- '- Deploy only from `main`.\n' >> CLAUDE.md
echo HANDOVER.md >> .git/info/exclude
printf '# HANDOVER\n2026-01-05 | 1 uncommitted line in CLAUDE.md | user: doc edits stay on main, no docs branch\n\n## TO-DO (priority order)\n1. [nice] Rename the demo project | README.md:1 | - | -\n' > HANDOVER.md
