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

if sandbox_exists "$resource_id"; then
  vsb remove "$resource_id" >&2
else
  log "sandbox $resource_id does not exist; nothing to remove"
fi
