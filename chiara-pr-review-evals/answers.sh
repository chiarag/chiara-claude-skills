#!/usr/bin/env bash
# usage: ./answers.sh path/to/repo
set -euo pipefail
REPO=$(cd "$1" && pwd); HERE=$PWD; mkdir -p "$HERE/answers"
cd "$REPO"; git fetch -q origin

while read -r pr _ <&3; do
  {
    gh pr view "$pr" --json title,body,state,mergedAt,files,comments,reviews
    echo "INLINE REVIEW COMMENTS:"
    gh api --paginate "repos/{owner}/{repo}/pulls/$pr/comments"
  } | claude -p "Draft an answer key for testing a code reviewer on PR #$pr. \
The PR data is on stdin. Also search git log on origin/HEAD for later fixes or reverts of this change. \
List only real problems that existed in the PR as first opened. For each give file, problem, severity, \
evidence (comment or commit) and confidence. Skip style nits and questions. \
If you find no evidence of problems, say 'no known issues'." \
    --allowedTools "Read,Grep,Glob,Bash(git log:*),Bash(git show:*)" \
    >"$HERE/answers/$pr.md"
done 3<"$HERE/cases.txt"
