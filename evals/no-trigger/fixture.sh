set -e
git init -q -b main
git config user.name eval; git config user.email eval@example.com
printf '# demo\n\n## Develop\n' > README.md
git add README.md; git commit -qm init
git init -q --bare -b main .git/origin.git
git remote add origin "$PWD/.git/origin.git"
git push -q -u origin main
printf '# HANDOVER\n2026-12-01\n\n## TO-DO (priority order)\n1. [must] Add a test for empty input | parse.py:1 | - | -\n' > HANDOVER.md
echo HANDOVER.md >> .git/info/exclude
