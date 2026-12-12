#!/usr/bin/env bash
# PreToolUse hook for Bash: every change must go through a branch and a PR.
# Blocks git commit / push / merge while on main, and any push that targets main.
# Exit code 2 blocks the tool call and shows the message to the agent.

input="$(cat)"
cmd="$(printf '%s' "$input" | python3 -c 'import sys, json; print(json.load(sys.stdin).get("tool_input", {}).get("command", ""))' 2>/dev/null)"

case "$cmd" in
  *"git commit"*|*"git push"*|*"git merge"*|*"git cherry-pick"*|*"git rebase"*) ;;
  *) exit 0 ;;
esac

block() {
  echo "Blocked by .claude/hooks/guard-main.sh: $1" >&2
  echo "Every change goes through a PR: create a branch from origin/main (task/<id>-<name>, chore/<name> or docs/<name>), commit there, push the branch and give the owner the PR link. Only the owner merges into main." >&2
  exit 2
}

# A push that names main as the target, from any branch.
case "$cmd" in
  *"git push"*" main"|*"git push"*" main "*|*"git push"*":main"*|*"git push"*"HEAD:main"*|*"git push"*"refs/heads/main"*)
    block "pushing to main is not allowed." ;;
esac

dir="${CLAUDE_PROJECT_DIR:-$(pwd)}"
branch="$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null)"
if [ "$branch" = "main" ] || [ "$branch" = "master" ]; then
  block "the current branch is $branch."
fi

exit 0
