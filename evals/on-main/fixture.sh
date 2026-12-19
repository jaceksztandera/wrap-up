set -e
git init -q -b main
git config user.name eval; git config user.email eval@example.com
printf '# demo\n\n## Develop\n' > README.md
printf 'test:\n\tPYTHONPATH=src pytest\n' > Makefile
printf '# CLAUDE.md\n\n- Deploy only from `main`.\n' > CLAUDE.md
git add README.md Makefile CLAUDE.md; git commit -qm init
# an old item with a title too long for one console line
echo HANDOVER.md >> .git/info/exclude
printf '# HANDOVER\n2026-12-01\n\n## TO-DO (priority order)\n1. [should] rename the demo to sample-app: the README title, the Makefile and the package name must change together, and the old name must keep working until March | README.md | - | -\n' > HANDOVER.md
git init -q --bare -b main .git/origin.git
git remote add origin "$PWD/.git/origin.git"
git push -q -u origin main
