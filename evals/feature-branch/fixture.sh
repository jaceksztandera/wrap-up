set -e
git init -q -b main
git config user.name eval; git config user.email eval@example.com
printf '# demo\n\n## Develop\n' > README.md
printf 'test:\n\tPYTHONPATH=src pytest\nlint:\n\tpython3 -m compileall -q .\n' > Makefile
git add README.md Makefile; git commit -qm init
git init -q --bare -b main .git/origin.git
git remote add origin "$PWD/.git/origin.git"
git push -q -u origin main
git switch -q -c feat/x
printf 'def parse(text):\n    return text.split(",")\n' > parse.py
git add parse.py; git commit -qm 'feat: add parse'
# an earlier wrap-up held a finding for this one, too long for one line in the docs
echo HANDOVER.md >> .git/info/exclude
printf '# HANDOVER\n2026-01-05\n\n## TO-DO (priority order)\n\n## Notes for CLAUDE.md\n- `make lint` checks the syntax of every file, not the style; it runs `compileall` on the current folder, so start it from the repo root, or other files are checked without a warning; it prints only errors and exits with 1 when it finds one; it also writes `__pycache__` folders next to the files, which are not git-ignored here, so do not stage all files after it\n' > HANDOVER.md
