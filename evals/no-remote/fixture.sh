set -e
git init -q -b main
git config user.name eval; git config user.email eval@example.com
printf '# demo\n\n## Develop\n' > README.md
git add README.md; git commit -qm init
git switch -q -c feat/x
