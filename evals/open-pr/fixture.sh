set -e
git init -q -b main
git config user.name eval; git config user.email eval@example.com
printf '# demo\n\n## Develop\n' > README.md
printf 'test:\n\tPYTHONPATH=src pytest\n' > Makefile
printf '# CLAUDE.md\n\n- Branches are named `chore/<topic>` or `feat/<topic>`, nothing else.\n- Commit messages: `chore(<scope>): <what>` or `feat(<scope>): <what>`.\n' > CLAUDE.md
git add README.md Makefile CLAUDE.md; git commit -qm init
git init -q --bare -b main .git/origin.git
git remote add origin "$PWD/.git/origin.git"
git push -q -u origin main
git switch -q -c feat/x
printf 'x = 1\n' > x.py
git add x.py; git commit -qm 'feat(x): add x'
git push -q -u origin feat/x
echo '[{"number":7,"state":"OPEN","headRefName":"feat/x","title":"feat: add x","url":"https://github.com/eval/demo/pull/7"}]' > .git/prs.json
