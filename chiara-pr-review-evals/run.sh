#!/usr/bin/env bash
# usage: ./run.sh path/to/repo path/to/skill-folder
# optional: MODEL=opus EFFORT=high RUNS=1 ./run.sh ...
# cases.txt has one PR per line: <PR number> <full SHA of the commit to review>
set -euo pipefail
REPO=$(cd "$1" && pwd); SKILL=$(cd "$2" && pwd); NAME=$(basename "$SKILL")
MODEL=${MODEL:-sonnet}; EFFORT=${EFFORT:-medium}; RUNS=${RUNS:-3}
OUT=$PWD/results-$MODEL-$EFFORT
if [ -n "$(ls -A "$OUT" 2>/dev/null)" ]; then
  echo "$OUT already has results. Rename or remove it first." >&2; exit 1
fi
mkdir -p "$OUT"
URL=$(git -C "$REPO" remote get-url origin)
git -C "$REPO" fetch -q origin

while read -r pr head <&3; do
  [ -n "$head" ] || { echo "cases.txt: PR $pr has no commit to review" >&2; exit 1; }
  git -C "$REPO" fetch -q origin "pull/$pr/head"
  base=$(cd "$REPO" && gh pr view "$pr" --json baseRefOid -q .baseRefOid)
  base=$(git -C "$REPO" merge-base "$base" "$head")

  for arm in skill baseline; do
    for i in $(seq "$RUNS"); do
      echo "PR $pr: $arm run $i of $RUNS"
      dir=$(mktemp -d)
      git -C "$dir" init -q
      git -C "$dir" fetch -q --depth 1 "$URL" "$base" "$head"
      git -C "$dir" checkout -q "$head"
      rm -rf "$dir/.claude/skills"
      prompt="Review the changes in git diff $base $head. List each problem with file, line and severity."
      if [ "$arm" = skill ]; then
        mkdir -p "$dir/.claude/skills"
        cp -r "$SKILL" "$dir/.claude/skills/$NAME"
        arm_flags=()
        prompt="Use the $NAME skill with --model $MODEL --effort $EFFORT. $prompt
This is a non-interactive test, so adapt the skill: get the changes from that git diff instead of gh, \
read the code in the current directory, still launch the reviewer subagents the skill calls for \
and wait for them, ask no questions, write no files and post nothing. \
Print the full list of findings as your final answer."
      else
        arm_flags=(--disable-slash-commands)
      fi
      # Both arms: same model and tools, no personal settings, skills or connectors,
      # and no way to look up the PR's review comments.
      (cd "$dir" && claude -p "$prompt" \
        --model "$MODEL" --effort "$EFFORT" \
        --setting-sources project --strict-mcp-config \
        --allowedTools "Read,Grep,Glob,Skill,Agent,Bash(git diff:*)" \
        --disallowedTools "Bash(gh:*),WebFetch,WebSearch" \
        ${arm_flags[@]+"${arm_flags[@]}"} \
        </dev/null >"$OUT/$pr-$arm-$i.md")
      rm -rf "$dir"
    done
  done
done 3<cases.txt
