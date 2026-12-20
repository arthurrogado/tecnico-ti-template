#!/usr/bin/env bash
# Commit and push every change in this repository.
#
# Usage:
#   scripts/git-sync.sh                       # default message
#   scripts/git-sync.sh "docs(wiki): ..."     # explicit message
#
# Stages tracked and untracked files, commits, and pushes to the current
# branch's upstream. If the push is rejected, it rebases on the remote and
# retries once. It never force-pushes.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "git-sync: not a git repository: $repo_root" >&2
  exit 1
fi

msg="${*:-chore: sync $(date '+%Y-%m-%d %H:%M')}"

git add -A

if git diff --cached --quiet; then
  echo "git-sync: nothing to commit"
  exit 0
fi

git commit -m "$msg"

if ! git push; then
  echo "git-sync: push rejected; rebasing on origin and retrying..." >&2
  git pull --rebase --autostash
  git push
fi

git --no-pager log -1 --oneline
