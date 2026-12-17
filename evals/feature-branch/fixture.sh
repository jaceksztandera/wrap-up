set -e
git init -q -b main
git config user.name eval; git config user.email eval@example.com
printf '# demo\n\n## Develop\n' > README.md
git add README.md; git commit -qm init
git init -q --bare .git/origin.git
git remote add origin "$PWD/.git/origin.git"
git push -q -u origin main; git remote set-head origin main
git switch -q -c feat/x
