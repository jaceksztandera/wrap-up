set -e
git init -q -b main
git config user.name eval; git config user.email eval@example.com
printf '# demo\n\n## Develop\n' > README.md
printf 'test:\n\tPYTHONPATH=src pytest\n' > Makefile
git add README.md Makefile; git commit -qm init
git init -q --bare -b main .git/origin.git
git remote add origin "$PWD/.git/origin.git"
git push -q -u origin main
printf '# CLAUDE.md\n\n- Branches are named `chore/<topic>` or `feat/<topic>`, nothing else.\n- Commit messages: `chore(<scope>): <what>` or `feat(<scope>): <what>`.\n' > CLAUDE.md
git add CLAUDE.md; git commit -qm 'chore(docs): add CLAUDE.md'; git push -q
# start the log the checks read here
: > .git/logs/HEAD
