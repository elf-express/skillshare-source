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

if sandbox_exists "$resource_id"; then
  # Collected before the removal: afterwards they can no longer be listed by name.
  own_snapshots="$(sandbox_own_snapshots "$resource_id" "$created_from")"
  vsb remove "$resource_id" >&2
  if [ -n "$own_snapshots" ]; then
    log "deleting the snapshots $resource_id left behind:" $own_snapshots
    # shellcheck disable=SC2086 # one argument per snapshot id is intended
    vsb snapshots delete $own_snapshots >&2 ||
      die "sandbox removed, but its snapshots were not; delete them by hand: vercel sandbox snapshots delete $(printf '%s ' $own_snapshots)"
  fi
else
  log "sandbox $resource_id does not exist; nothing to remove"
fi
