#!/usr/bin/env bash
# Orca recipe `destroy`: permanently remove the workspace's sandbox. Also used
# after a failed create, when the payload has an instance id but no result.
set -euo pipefail
# shellcheck source=scripts/orca-vm/vercel-lib.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/vercel-lib.sh"

payload="$(cat)"
require_tools vercel node
load_config
resource_id="$(lifecycle_resource_id "$payload")"

case "$resource_id" in
  orca-*) ;;
  *) die "refusing to remove $resource_id: not a sandbox this recipe names (orca-*)" ;;
esac
[ "$resource_id" != "$base_name" ] && [ "$resource_id" != "$base_name-auth" ] ||
  die "refusing to remove the snapshot build sandbox $resource_id"

# The image this sandbox booted from must survive; it may differ from today's state.
created_from="$(node -e '
  const payload = JSON.parse(process.argv[1] || "{}");
  process.stdout.write(String(payload.recipeResult?.userData?.snapshotId ?? ""));
' "$payload")"

pending_file="$(pending_snapshots_file "$resource_id")"

if sandbox_exists "$resource_id"; then
  # The ids are written to disk before the sandbox goes: once it is removed
  # they can only be found by id. A destroy that fails after this point is
  # finished by the next run, which takes the branch below.
  own_snapshots="$(sandbox_own_snapshots "$resource_id" "$created_from")" ||
    die "could not work out which snapshots belong to $resource_id; nothing was removed"
  if [ -n "$own_snapshots" ]; then
    mkdir -p "$(dirname "$pending_file")"
    printf '%s\n' "$own_snapshots" >>"$pending_file"
  fi
  vsb remove "$resource_id" >&2
else
  log "sandbox $resource_id does not exist; nothing to remove"
fi

delete_pending_snapshots "$resource_id" ||
  die "sandbox $resource_id is gone, but some of its snapshots are not; run destroy again, or delete them by hand: vercel sandbox snapshots delete $(tr '\n' ' ' <"$pending_file")"
