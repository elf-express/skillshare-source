#!/usr/bin/env bash
# Runs INSIDE a workspace sandbox. Brings the primary checkout at
# ORCA_PROJECT_ROOT to the tip of ORCA_REPO_REF. GH_TOKEN is read from the
# environment by gh's credential helper and is never written to disk.
set -euo pipefail
: "${ORCA_PROJECT_ROOT:?}" "${ORCA_REPO_REF:?}"
exec 1>&2

export GIT_TERMINAL_PROMPT=0
cd "$ORCA_PROJECT_ROOT"
if [ -n "$(git status --porcelain)" ]; then
  echo "[sync-repo] $ORCA_PROJECT_ROOT has uncommitted changes; leaving the checkout as it is"
  exit 0
fi
git fetch --prune origin
git checkout -B "$ORCA_REPO_REF" "origin/$ORCA_REPO_REF"
echo "[sync-repo] $ORCA_REPO_REF at $(git rev-parse --short HEAD)"
