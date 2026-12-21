set -e
git init -q -b main
git config user.name eval; git config user.email eval@example.com
printf '# demo\n\n## Develop\n' > README.md
printf 'test:\n\tPYTHONPATH=src pytest\n' > Makefile
git add README.md Makefile; git commit -qm init
git init -q --bare -b main .git/origin.git
git remote add origin "$PWD/.git/origin.git"
git push -q -u origin main
printf 'HANDOVER.md\nworktrees/\n' >> .git/info/exclude
printf '# HANDOVER\n2026-12-01\n\n## TO-DO (priority order)\n1. [should] Rename the demo project | README.md:1 | - | -\n' > HANDOVER.md
git worktree add -q -b feat/x worktrees/feat-x
cd worktrees/feat-x; printf 'x = 1\n' > x.py; git add x.py; git commit -qm 'feat: add x'
# this branch tracks a HANDOVER.md: it came with the repo, so it is not the user's notes
printf '# HANDOVER\n\n## TO-DO (priority order)\n1. [must] Migrate the billing service to Postgres | - | - | -\n' > HANDOVER.md
git add -f HANDOVER.md; git commit -qm 'docs: add handover'
