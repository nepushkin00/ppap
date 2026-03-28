#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   scripts/publish-to-github.sh git@github.com:<user>/<repo>.git
#   scripts/publish-to-github.sh https://github.com/<user>/<repo>.git

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <github_repo_url>"
  exit 1
fi

REPO_URL="$1"
CURRENT_BRANCH="$(git branch --show-current)"

if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "$REPO_URL"
else
  git remote add origin "$REPO_URL"
fi

echo "[publish] Current branch: $CURRENT_BRANCH"
echo "[publish] Pushing $CURRENT_BRANCH -> main"

git push -u origin "$CURRENT_BRANCH:main"

echo "[publish] Pushing tags"
git push origin --tags

echo "[publish] Done. Open your GitHub repository page and refresh."
