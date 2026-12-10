#!/usr/bin/env bash
# Shared helpers for the Vercel Sandbox recipe scripts. Sourced, never executed.
#
# Contract for every script that sources this file:
#   - stdout carries exactly one JSON object (the script's result); everything
#     else goes to stderr.
#   - no secret is written to a file, the state file, or a commit. Tokens travel
#     only through `vercel sandbox exec --env`.
#   - bash 3.2 compatible (macOS /bin/bash): no mapfile, no associative arrays.

orca_vm_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
remote_dir="$orca_vm_dir/remote"
repo_root="$(cd "$orca_vm_dir/../.." && pwd)"

# The state file is per user, not per checkout: snapshot ids, scope and project
# belong to one person's Vercel account, and every worktree of this repo
# (including the primary checkout Orca runs recipes from) must see the same file.
state_file="${ORCA_VERCEL_STATE_FILE:-${XDG_CONFIG_HOME:-$HOME/.config}/orca-vm/skillshare-source/vercel-state.json}"

# Orca's headless server for Linux. The checksums are pinned here on purpose
# (Orca docs: keep the release's checksum in your script, do not download it
# next to the archive). To upgrade: change all three together from
# https://github.com/stablyai/orca/releases/download/v<version>/orca-server-sha256sums.txt
# and rebuild the base and auth snapshots.
ORCA_SERVER_VERSION_PIN="1.4.299"
ORCA_SERVER_SHA256_X64_PIN="76dd881e536d2d4ea5355f6ed7299538424cd43b6ce6bd13c7386117ea0eb53d"
ORCA_SERVER_SHA256_ARM64_PIN="78f36bedf39d794a088212443734495bc136cab009bf1ae4fe5c9456080bb252"

log() { printf '%s\n' "$*" >&2; }
die() {
  log "error: $*"
  exit 1
}

require_tools() {
  local tool
  for tool in "$@"; do
    command -v "$tool" >/dev/null 2>&1 || die "$tool is not on PATH (see scripts/orca-vm/README.md, prerequisites)"
  done
}

# json_value <key>: a top-level string or number from the state file, or empty.
json_value() {
  [ -f "$state_file" ] || return 0
  node -e '
    const fs = require("node:fs");
    const state = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
    const value = state[process.argv[2]];
    if (typeof value === "string" || typeof value === "number") process.stdout.write(String(value));
  ' "$state_file" "$1"
}

# cfg <ENV_NAME> <stateKey> [fallback]: env var, then state, then fallback.
cfg() {
  local from_env="${!1:-}"
  if [ -n "$from_env" ]; then
    printf '%s' "$from_env"
    return 0
  fi
  local from_state
  from_state="$(json_value "$2")"
  if [ -n "$from_state" ]; then
    printf '%s' "$from_state"
    return 0
  fi
  printf '%s' "${3:-}"
}

# merge_state key value [key value ...]: merge into the state file and print
# the merged JSON on stdout. Refuses anything that looks like a credential.
merge_state() {
  mkdir -p "$(dirname "$state_file")"
  node -e '
    const fs = require("node:fs");
    const [file, ...pairs] = process.argv.slice(1);
    let state = {};
    try { state = JSON.parse(fs.readFileSync(file, "utf8")); } catch (error) {
      if (error.code !== "ENOENT") throw error;
    }
    for (let i = 0; i < pairs.length; i += 2) {
      const key = pairs[i];
      const value = pairs[i + 1];
      if (/token|secret|password|credential/i.test(key)) throw new Error(`refusing to store ${key} in state`);
      if (value === "") continue;
      state[key] = key === "port" ? Number(value) : value;
    }
    fs.writeFileSync(file, JSON.stringify(state, null, 2) + "\n");
    process.stdout.write(JSON.stringify(state) + "\n");
  ' "$state_file" "$@"
}

# load_config: resolve every non-secret setting. Nothing is invented for scope
# or project: when they are empty the Vercel CLI uses its own linked defaults.
load_config() {
  # A state file that exists but does not parse must stop everything here, at
  # the top level. Inside $(...) bash 3.2 drops `set -e`, so a failing
  # json_value would otherwise read as "no value" and, in destroy, empty the
  # list of image snapshots that must never be deleted.
  if [ -f "$state_file" ]; then
    node -e 'JSON.parse(require("node:fs").readFileSync(process.argv[1], "utf8"))' "$state_file" 2>/dev/null ||
      die "state file is not valid JSON: $state_file (fix or remove it; nothing was changed)"
  fi
  base_name="$(cfg ORCA_VERCEL_BASE_NAME baseName orca-skillshare-base)"
  snapshot_id="$(cfg ORCA_VERCEL_SNAPSHOT_ID snapshotId)"
  scope="$(cfg ORCA_VERCEL_SCOPE scope)"
  project="$(cfg ORCA_VERCEL_PROJECT project)"
  region="$(cfg ORCA_VERCEL_REGION region)"
  vcpus="$(cfg ORCA_VERCEL_VCPUS vcpus)"
  # 30m fits the Hobby cap (45m). Raise it in state on a plan that allows more.
  timeout="$(cfg ORCA_VERCEL_TIMEOUT timeout 30m)"
  snapshot_expiration="$(cfg ORCA_VERCEL_SNAPSHOT_EXPIRATION snapshotExpiration 30d)"
  port="$(cfg ORCA_VERCEL_PORT port 7331)"
  repo_url="$(cfg ORCA_VERCEL_REPO_URL repoUrl https://github.com/elf-express/skillshare-source.git)"
  repo_ref="$(cfg ORCA_VERCEL_REPO_REF repoRef dev)"
  project_root="$(cfg ORCA_VERCEL_PROJECT_ROOT projectRoot /vercel/sandbox/skillshare-source)"

  case "$project_root" in
    /*) ;;
    *) die "projectRoot must be an absolute path on the sandbox, got: $project_root" ;;
  esac
  case "$port" in
    '' | *[!0-9]*) die "port must be a number, got: $port" ;;
  esac

  vercel_args=()
  [ -z "$scope" ] || vercel_args+=(--scope "$scope")
  [ -z "$project" ] || vercel_args+=(--project "$project")

  create_args=(--timeout "$timeout" --publish-port "$port")
  [ -z "$region" ] || create_args+=(--region "$region")
  [ -z "$vcpus" ] || create_args+=(--vcpus "$vcpus")
}

# vsb <subcommand> [args...]: `vercel sandbox` with scope/project applied.
# The guarded expansion keeps an empty array safe under `set -u` on bash 3.2.
vsb() {
  local sub="$1"
  shift
  vercel sandbox "$sub" ${vercel_args[@]+"${vercel_args[@]}"} "$@"
}

# Git token for the private repo: GH_TOKEN, GITHUB_TOKEN, then `gh auth token`.
resolve_gh_token() {
  gh_token="${GH_TOKEN:-${GITHUB_TOKEN:-}}"
  if [ -z "$gh_token" ] && command -v gh >/dev/null 2>&1; then
    gh_token="$(gh auth token 2>/dev/null || true)"
  fi
  [ -n "$gh_token" ] || die "no Git token: export GH_TOKEN or GITHUB_TOKEN, or run 'gh auth login'"
}

# sandbox_name <recipe-id> <instance-id>: the per-workspace sandbox name.
# create, resume and destroy must all derive the same name, because a destroy
# after a failed create gets the instance id but no recipe result.
sandbox_name() {
  local recipe="$1" instance="$2" max
  recipe="$(printf '%s' "$recipe" | tr -c 'A-Za-z0-9-' '-')"
  instance="$(printf '%s' "$instance" | tr -c 'A-Za-z0-9-' '-')"
  [ -n "$instance" ] || die "no instance id (ORCA_VM_INSTANCE_ID)"
  # 128 is the name cap the Orca guide quotes for Vercel; `vercel sandbox create
  # --help` (68.9.0) does not state one. Keep the unique instance suffix whole.
  max=$((128 - ${#instance} - 6))
  [ "$max" -gt 0 ] || die "ORCA_VM_INSTANCE_ID is too long for a sandbox name"
  printf 'orca-%s-%s' "${recipe:0:max}" "$instance"
}

# sandbox_exists <name>: 0 when a sandbox with exactly this name exists
# (running or stopped), 1 when it does not. Dies when the listing itself fails,
# so a provider error is never read as "absent".
sandbox_exists() {
  local listing
  listing="$(vsb list --all --name-prefix "$1" 2>&1)" || {
    log "$listing"
    die "could not list sandboxes to look for $1"
  }
  printf '%s\n' "$listing" | grep -Eq "(^|[^A-Za-z0-9-])$1([^A-Za-z0-9-]|\$)"
}

# sandbox_own_snapshots <name> [extra-id-to-keep]: ids of the snapshots that
# belong to this sandbox (one is taken every time its session stops), one per
# line. Removing a sandbox leaves them behind, each billed for storage until it
# expires, and `remove --delete-orphan-snapshots` did not delete them when
# tested on 2026-12-10 (CLI 68.9.0). The image snapshots recorded in state are
# filtered out even if the listing were to include them; load_config has
# already refused a state file that cannot be read.
sandbox_own_snapshots() {
  local listing keep_a keep_b keep_c id
  listing="$(vsb snapshots list --name "$1" --limit 50 2>&1)" || {
    log "$listing"
    die "could not list the snapshots of $1"
  }
  keep_a="$(json_value snapshotId)"
  keep_b="$(json_value authSourceSnapshotId)"
  keep_c="${2:-}"
  # The listing keeps rows for snapshots that are already gone (status
  # "deleted", e.g. evicted by --keep-last-snapshots); deleting one again fails.
  printf '%s\n' "$listing" | { grep -Ev '[[:space:]]deleted([[:space:]]|$)' || true; } |
    { grep -Eo 'snap_[A-Za-z0-9]+' || true; } | sort -u | while read -r id; do
    [ "$id" != "$keep_a" ] && [ "$id" != "$keep_b" ] && [ "$id" != "$keep_c" ] && [ "$id" != "$snapshot_id" ] || continue
    printf '%s\n' "$id"
  done
}

# Snapshot ids still to delete for a sandbox that is being destroyed, kept on
# disk next to the state file. Once the sandbox is removed its snapshots can
# only be found by id, so a destroy that removed the sandbox and then failed
# must be able to finish the job when Orca runs it again.
pending_snapshots_file() {
  printf '%s/pending-snapshot-deletes/%s' "$(dirname "$state_file")" "$1"
}

# delete_pending_snapshots <name>: delete every id in the pending file, one by
# one, and drop the ids that are gone. Returns 1 while any id is left.
delete_pending_snapshots() {
  local file id out left=""
  file="$(pending_snapshots_file "$1")"
  [ -f "$file" ] || return 0
  while read -r id; do
    case "$id" in snap_*) ;; *) continue ;; esac
    if out="$(vsb snapshots delete "$id" 2>&1)"; then
      log "deleted snapshot $id"
    elif printf '%s' "$out" | grep -Eqi 'status "deleted"|not[ _]found|does not exist'; then
      log "snapshot $id was already gone"
    else
      log "$out"
      left="$left $id"
    fi
  done <"$file"
  if [ -n "$left" ]; then
    printf '%s\n' $left >"$file"
    return 1
  fi
  rm -f "$file"
}

# remote_run <sandbox> <script> <timeout> [--env K=V ...]
# Uploads scripts/orca-vm/remote/<script> and runs it with bash. The script's
# stdout is this function's stdout; upload noise goes to stderr.
remote_run() {
  local name="$1" script="$2" run_timeout="$3"
  shift 3
  local remote_path="/tmp/orca-vm-$script"
  [ -f "$remote_dir/$script" ] || die "missing remote script: $remote_dir/$script"
  vsb write "$name" "$remote_path" --mode 700 <"$remote_dir/$script" >&2
  vsb exec "$name" --timeout "$run_timeout" "$@" -- bash "$remote_path"
}

# sandbox_pairing_address <sandbox>: wss:// address of the published port.
sandbox_pairing_address() {
  local out domain
  out="$(vsb domain "$1" "$port" 2>&1)" || {
    log "$out"
    die "could not read the public domain of $1 port $port"
  }
  domain="$(printf '%s\n' "$out" | sed -nE 's#^[[:space:]]*(https?://)?([A-Za-z0-9.-]+\.[A-Za-z]{2,})/?[[:space:]]*$#\2#p' | tail -1)"
  [ -n "$domain" ] || {
    log "$out"
    die "no public domain in 'vercel sandbox domain' output"
  }
  printf 'wss://%s' "$domain"
}

# start_serve <sandbox> <instance-id>: (re)start the Orca server in the sandbox
# and print the final recipe-result JSON on stdout.
start_serve() {
  local name="$1" instance="$2" pairing recipe_json
  pairing="$(sandbox_pairing_address "$name")"
  resolve_gh_token
  # The commit identity is copied from the caller's git config so commits made
  # in the sandbox are attributed to them. It is not a credential.
  recipe_json="$(remote_run "$name" start-serve.sh 90s \
    --env "ORCA_PORT=$port" \
    --env "ORCA_PROJECT_ROOT=$project_root" \
    --env "ORCA_PAIRING_ADDRESS=$pairing" \
    --env "ORCA_INSTANCE_ID=$instance" \
    --env "ORCA_GIT_USER_NAME=$(git -C "$repo_root" config user.name 2>/dev/null || true)" \
    --env "ORCA_GIT_USER_EMAIL=$(git -C "$repo_root" config user.email 2>/dev/null || true)" \
    --env "GH_TOKEN=$gh_token")"
  node -e '
    const lines = process.argv[1].split("\n").map((line) => line.trim()).filter(Boolean);
    const parsed = JSON.parse(lines[lines.length - 1]);
    if (!parsed.pairingCode || !parsed.projectRoot) throw new Error("orca serve returned no pairingCode/projectRoot");
    process.stdout.write(JSON.stringify({
      ...parsed,
      schemaVersion: 1,
      userData: { ...parsed.userData, provider: "vercel-sandbox", resourceId: process.argv[2], snapshotId: process.argv[3] },
    }) + "\n");
  ' "$recipe_json" "$name" "$snapshot_id"
}

# lifecycle_resource_id <payload-json>: sandbox name from the lifecycle payload,
# falling back to the name derived from the instance id.
lifecycle_resource_id() {
  local from_payload instance
  from_payload="$(node -e '
    const payload = JSON.parse(process.argv[1] || "{}");
    process.stdout.write(String(payload.recipeResult?.userData?.resourceId ?? ""));
  ' "$1")"
  if [ -n "$from_payload" ]; then
    printf '%s' "$from_payload"
    return 0
  fi
  instance="$(node -e '
    const payload = JSON.parse(process.argv[1] || "{}");
    process.stdout.write(String(payload.instanceId ?? ""));
  ' "$1")"
  instance="${instance:-${ORCA_VM_INSTANCE_ID:-}}"
  [ -n "$instance" ] || die "no resource id and no instance id in the lifecycle payload"
  sandbox_name "${ORCA_RECIPE_ID:-vercel-sandbox}" "$instance"
}

lifecycle_instance_id() {
  node -e '
    const payload = JSON.parse(process.argv[1] || "{}");
    process.stdout.write(String(payload.instanceId ?? ""));
  ' "$1"
}
