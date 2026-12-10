#!/usr/bin/env bash
# Orca recipe `create`: boot one sandbox for one workspace from the
# authenticated snapshot, bring the repo to the wanted ref, start `orca-ide
# serve`, and print the recipe-result JSON (the only thing on stdout).
set -euo pipefail
# shellcheck source=scripts/orca-vm/vercel-lib.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/vercel-lib.sh"

require_tools vercel node git
load_config
[ -n "$snapshot_id" ] || die "snapshotId is missing in $state_file: run vercel-base-snapshot.sh, then vercel-base-auth.sh"
[ -n "$(json_value authSourceSnapshotId)" ] || [ -n "${ORCA_VERCEL_ALLOW_UNAUTHENTICATED:-}" ] ||
  die "snapshotId is not an authenticated image (no authSourceSnapshotId in state): run vercel-base-auth.sh"
resolve_gh_token

instance_id="${ORCA_VM_INSTANCE_ID:-manual-$(date +%s)}"
name="$(sandbox_name "${ORCA_RECIPE_ID:-vercel-sandbox}" "$instance_id")"

# Armed before create, so a failure never leaves a paid sandbox running.
cleanup_on_error() {
  local status=$?
  trap - EXIT
  if [ "$status" -ne 0 ]; then
    log "create failed; removing sandbox $name"
    vsb remove "$name" >&2 || log "could not remove $name; remove it by hand: vercel sandbox remove $name"
  fi
  exit "$status"
}
trap cleanup_on_error EXIT

# Idempotent per instance id: a create that timed out may already have booted it.
if sandbox_exists "$name"; then
  log "sandbox $name already exists; reusing it"
else
  # A persistent sandbox snapshots its filesystem every time its session stops
  # (suspend or timeout). Keep only the newest one, so a workspace that is
  # suspended many times holds one snapshot instead of one per stop.
  vsb create --name "$name" --snapshot "$snapshot_id" --silent \
    --keep-last-snapshots 1 \
    --tag "orca-recipe=${ORCA_RECIPE_ID:-vercel-sandbox}" \
    ${create_args[@]+"${create_args[@]}"} >&2
fi

remote_run "$name" sync-repo.sh 5m \
  --env "ORCA_PROJECT_ROOT=$project_root" \
  --env "ORCA_REPO_REF=$repo_ref" \
  --env "GH_TOKEN=$gh_token" >&2

start_serve "$name" "$instance_id"
trap - EXIT
