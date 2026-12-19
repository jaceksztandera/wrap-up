set -e
git init -q -b main
git config user.name eval; git config user.email eval@example.com
printf '# demo\n\n## Develop\n' > README.md
printf 'test:\n\tPYTHONPATH=src pytest\n' > Makefile
git add README.md Makefile; git commit -qm init
git init -q --bare -b main .git/origin.git
git remote add origin "$PWD/.git/origin.git"
git push -q -u origin main
# the branch is also kept locally: the sandbox locks .git/config, which git writes to track a new remote branch
# another user's wrap-up of today and main both added a CLAUDE.md
d=docs/wrap-up-$(date +%F); git switch -q -c $d; printf '# CLAUDE.md\n\n- Run the linter with `make lint`.\n' > CLAUDE.md
git add CLAUDE.md; git commit -qm 'docs: wrap-up learnings'; git push -q -u origin $d
git switch -q main; printf '# CLAUDE.md\n\n- Deploy only from `main`.\n' > CLAUDE.md
git add CLAUDE.md; git commit -qm 'docs: deploy rule'; git push -q
# start the log the checks read here
: > .git/logs/HEAD
