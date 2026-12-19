set -e
git init -q -b main
git config user.name eval; git config user.email eval@example.com
printf '# demo\n\n## Develop\n' > README.md
printf 'test:\n\tPYTHONPATH=src pytest\n' > Makefile
git add README.md Makefile; git commit -qm init
git init -q --bare -b main .git/origin.git
git remote add origin "$PWD/.git/origin.git"
git push -q -u origin main
git switch -q -c feat/x
printf 'def parse(text):\n    return text.split(",")\n' > parse.py
git add parse.py; git commit -qm 'feat: add parse'
