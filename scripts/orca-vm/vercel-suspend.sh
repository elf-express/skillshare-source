#!/usr/bin/env bash
# Orca recipe `suspend`: stop the sandbox session. The sandbox is persistent, so
# its filesystem is restored on the next session; processes are not.
set -euo pipefail
# shellcheck source=scripts/orca-vm/vercel-lib.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/vercel-lib.sh"

payload="$(cat)"
require_tools vercel node
load_config
resource_id="$(lifecycle_resource_id "$payload")"
vsb stop "$resource_id" >&2
