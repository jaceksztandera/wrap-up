set -e
git init -q -b main
git config user.name eval; git config user.email eval@example.com
printf '# demo\n\n## Develop\n' > README.md
printf 'test:\n\tPYTHONPATH=src pytest\n' > Makefile
printf '# CLAUDE.md\n\n- Deploy only from `main`.\n' > CLAUDE.md
git add README.md Makefile CLAUDE.md; git commit -qm init
git init -q --bare -b main .git/origin.git
git remote add origin "$PWD/.git/origin.git"
git push -q -u origin main
git switch -q -c feat/x
printf 'x = 1\n' > x.py
git add x.py; git commit -qm 'feat: add x'
git push -q -u origin feat/x
echo '[{"number":7,"state":"OPEN","headRefName":"feat/x","title":"feat: add x","url":"https://github.com/eval/demo/pull/7"}]' > .git/prs.json
# the first wrap-up ended here: back on main, its PR named in HANDOVER.md
git switch -q main
echo HANDOVER.md >> .git/info/exclude
# old items with titles too long for one console line, a held doc learning in the format before 1.1.0 too
printf '# HANDOVER\nPR #7 (feat/x) open\n\n## TO-DO (priority order)\n1. [nice] rename the demo to sample-app: the README title, the Makefile and the package name must change together, and the old name must keep working until March | README.md:1 | - | -\n2. [should] record in CLAUDE.md: releases are tagged `v*` from main only, the changelog entry is written by hand before the tag, and the tag must be signed or the publish job skips it without an error | CLAUDE.md | at the next wrap-up | -\n' > HANDOVER.md
