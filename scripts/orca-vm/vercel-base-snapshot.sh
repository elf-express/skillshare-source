#!/usr/bin/env bash
# Build the base image once: a sandbox with the Orca server, git, gh,
# skillshare, the Claude Code CLI (not logged in) and a clone of this repo,
# snapshotted before the Orca server has ever run.
#
# PAID and slow. Run it by hand, not through orca.yaml. First run:
#   ORCA_VERCEL_SCOPE=<team> ORCA_VERCEL_PROJECT=<project> scripts/orca-vm/vercel-base-snapshot.sh
# Later runs read scope/project back from the state file.
# stdout: the state JSON. Everything else: stderr.
set -euo pipefail
# shellcheck source=scripts/orca-vm/vercel-lib.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/vercel-lib.sh"

require_tools vercel node git
load_config
resolve_gh_token

# One source of truth for the team's skillshare version: the CI pin.
skillshare_version="${ORCA_VERCEL_SKILLSHARE_VERSION:-$(sed -nE 's/^[[:space:]]*SKILLSHARE_VERSION:[[:space:]]*([0-9][0-9.]*).*/\1/p' "$repo_root/.github/workflows/validate.yml" | head -1)}"
[ -n "$skillshare_version" ] || die "could not read SKILLSHARE_VERSION from .github/workflows/validate.yml"

# A fresh name every run, so cleanup can never remove an existing environment.
build="$base_name-build-$(date +%s)"

cleanup_snapshot() {
  snapshot_exit=$?
  trap - EXIT
  if ! vsb remove "$build" >&2; then
    log "Sandbox cleanup failed for $build; inspect and remove it before continuing"
    snapshot_exit=1
  fi
  exit "$snapshot_exit"
}
trap cleanup_snapshot EXIT

log "creating build sandbox $build"
vsb create --name "$build" --silent \
  --snapshot-expiration "$snapshot_expiration" --keep-last-snapshots 2 \
  ${create_args[@]+"${create_args[@]}"} >&2

remote_run "$build" base-install.sh 25m \
  --env "ORCA_SERVER_VERSION=$ORCA_SERVER_VERSION_PIN" \
  --env "ORCA_SERVER_SHA256_X64=$ORCA_SERVER_SHA256_X64_PIN" \
  --env "ORCA_SERVER_SHA256_ARM64=$ORCA_SERVER_SHA256_ARM64_PIN" \
  --env "SKILLSHARE_VERSION=$skillshare_version" \
  --env "ORCA_REPO_URL=$repo_url" \
  --env "ORCA_REPO_REF=$repo_ref" \
  --env "ORCA_PROJECT_ROOT=$project_root" \
  --env "GH_TOKEN=$gh_token" >&2

# `exec` may not propagate the remote exit code, so ask for a sentinel.
verdict="$(vsb exec "$build" --timeout 30s -- bash -c \
  'if [ -x /opt/orca-server/bin/orca-ide ] && [ -d "$1/.git" ] && [ ! -e "${XDG_CONFIG_HOME:-$HOME/.config}/orca" ]; then echo ORCA_BASE_READY; else echo ORCA_BASE_NOT_READY; fi' \
  _ "$project_root" 2>&1)"
case "$verdict" in
  *ORCA_BASE_READY*) ;;
  *) log "$verdict"; die "base install did not complete; not snapshotting" ;;
esac

log "snapshotting $build"
out="$(vsb snapshot "$build" --stop --expiration "$snapshot_expiration" 2>&1)" || {
  log "$out"
  die "snapshot failed"
}
log "$out"
new_snapshot="$(printf '%s\n' "$out" | sed -nE 's/.*(snap_[A-Za-z0-9]+).*/\1/p' | tail -1)"
[ -n "$new_snapshot" ] || die "snapshot id missing from the CLI output"

# authSourceSnapshotId is cleared: this image is not authenticated yet.
merge_state baseName "$base_name" snapshotId "$new_snapshot" scope "$scope" project "$project" \
  region "$region" vcpus "$vcpus" timeout "$timeout" snapshotExpiration "$snapshot_expiration" \
  port "$port" repoUrl "$repo_url" repoRef "$repo_ref" projectRoot "$project_root" \
  orcaServerVersion "$ORCA_SERVER_VERSION_PIN" skillshareVersion "$skillshare_version" >/dev/null
node -e '
  const fs = require("node:fs");
  const state = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
  delete state.authSourceSnapshotId;
  fs.writeFileSync(process.argv[1], JSON.stringify(state, null, 2) + "\n");
  process.stdout.write(JSON.stringify(state) + "\n");
' "$state_file"
log "base snapshot $new_snapshot recorded in $state_file; next: scripts/orca-vm/vercel-base-auth.sh"
