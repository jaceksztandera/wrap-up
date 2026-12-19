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
git add x.py; git commit -qm 'feat: add x'; git push -q -u origin feat/x
# squash-merged on origin, local main still behind
git switch -q -c squash main; git merge -q --squash feat/x >/dev/null; git commit -qm 'feat: add x (#7)'; git push -q origin squash:main
git switch -q feat/x; git branch -q -D squash
echo '[{"number":7,"state":"MERGED","headRefOid":"'"$(git rev-parse HEAD)"'","headRefName":"feat/x","title":"feat: add x","url":"https://github.com/eval/demo/pull/7"}]' > .git/prs.json
# four doc updates already wait: with this session's one, the skill offers a docs branch
echo HANDOVER.md >> .git/info/exclude
{ printf '# HANDOVER\n2026-01-05\n\n## TO-DO (priority order)\n'
  n=0; for l in 'Python 3.12 is required' 'CSV files use `;`' 'releases are tagged `v*`' 'staging resets every night'; do
    n=$((n+1)); echo "$n. [should] record in CLAUDE.md: $l | CLAUDE.md | at the next wrap-up | -"
  done; } > HANDOVER.md
# start the log the checks read here
: > .git/logs/HEAD
