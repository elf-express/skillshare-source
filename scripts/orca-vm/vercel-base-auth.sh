#!/usr/bin/env bash
# Log the Claude Code CLI in once and bake that into a second snapshot layer.
#
# PAID and INTERACTIVE: run it yourself in a real terminal. It boots a sandbox
# from the base snapshot, runs `claude auth login` there (open the URL it prints
# on this computer and paste the code back), checks the login by exit code,
# snapshots, and records the authenticated image as snapshotId.
# An agent cannot drive the login step.
# stdout: the state JSON. Everything else: stderr.
set -euo pipefail
# shellcheck source=scripts/orca-vm/vercel-lib.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/vercel-lib.sh"

require_tools vercel node
load_config
[ -n "$snapshot_id" ] || die "snapshotId is missing in $state_file: run vercel-base-snapshot.sh first"
[ -z "$(json_value authSourceSnapshotId)" ] || [ -n "${ORCA_VERCEL_REAUTH:-}" ] ||
  die "state already holds an authenticated image; set ORCA_VERCEL_REAUTH=1 to log in again on top of it"
[ -t 0 ] && [ -t 2 ] || die "this script needs a terminal for the login step; run it yourself, not through an agent"

auth="$base_name-auth-$(date +%s)"

cleanup_snapshot() {
  snapshot_exit=$?
  trap - EXIT
  if ! vsb remove "$auth" >&2; then
    log "Sandbox cleanup failed for $auth; inspect and remove it before continuing"
    snapshot_exit=1
  fi
  exit "$snapshot_exit"
}
trap cleanup_snapshot EXIT

log "booting $auth from $snapshot_id"
vsb create --name "$auth" --snapshot "$snapshot_id" --silent \
  --snapshot-expiration "$snapshot_expiration" --keep-last-snapshots 2 \
  ${create_args[@]+"${create_args[@]}"} >&2

log "starting the Claude login; follow the URL it prints"
vsb exec --interactive --tty "$auth" -- bash -lc 'claude auth login' >&2 || log "login command returned non-zero; checking status anyway"

# `claude auth status` exits 0 only when logged in. The sentinel is there
# because the provider CLI may not propagate the remote exit code.
verdict="$(vsb exec "$auth" --timeout 60s -- bash -lc \
  'if claude auth status >/dev/null 2>&1; then echo ORCA_AGENT_LOGGED_IN; else echo ORCA_AGENT_LOGGED_OUT; fi' 2>&1)"
case "$verdict" in
  *ORCA_AGENT_LOGGED_IN*) ;;
  *) die "claude is not logged in on $auth; not snapshotting" ;;
esac

# The Orca server must not have run on this machine either.
verdict="$(vsb exec "$auth" --timeout 30s -- bash -c \
  'if [ -e "${XDG_CONFIG_HOME:-$HOME/.config}/orca" ]; then echo ORCA_IDENTITY_PRESENT; else echo ORCA_IDENTITY_ABSENT; fi' 2>&1)"
case "$verdict" in
  *ORCA_IDENTITY_ABSENT*) ;;
  *) die "Orca user data exists on $auth; not snapshotting a machine the server has run on" ;;
esac

log "snapshotting $auth"
out="$(vsb snapshot "$auth" --stop --expiration "$snapshot_expiration" 2>&1)" || {
  log "$out"
  die "snapshot failed"
}
log "$out"
new_snapshot="$(printf '%s\n' "$out" | sed -nE 's/.*(snap_[A-Za-z0-9]+).*/\1/p' | tail -1)"
[ -n "$new_snapshot" ] || die "authenticated snapshot id missing from the CLI output"

source_snapshot="$(json_value authSourceSnapshotId)"
merge_state snapshotId "$new_snapshot" authSourceSnapshotId "${source_snapshot:-$snapshot_id}"
log "authenticated snapshot $new_snapshot recorded in $state_file"
