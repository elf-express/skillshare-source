#!/usr/bin/env bash
# Orca recipe `resume`: start a new session on the stopped sandbox (running a
# command does that), restart the Orca server, and print fresh recipe JSON,
# because the pairing changes with every server start.
set -euo pipefail
# shellcheck source=scripts/orca-vm/vercel-lib.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/vercel-lib.sh"

payload="$(cat)"
require_tools vercel node git
load_config
resource_id="$(lifecycle_resource_id "$payload")"
instance_id="$(lifecycle_instance_id "$payload")"
instance_id="${instance_id:-${ORCA_VM_INSTANCE_ID:-$resource_id}}"

# Keep reporting the snapshot the sandbox was created from, not today's state.
created_from="$(node -e '
  const payload = JSON.parse(process.argv[1] || "{}");
  process.stdout.write(String(payload.recipeResult?.userData?.snapshotId ?? ""));
' "$payload")"
snapshot_id="${created_from:-$snapshot_id}"

vsb exec "$resource_id" --timeout 60s -- true >&2
start_serve "$resource_id" "$instance_id"
