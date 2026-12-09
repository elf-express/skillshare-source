#!/usr/bin/env bash
# Runs INSIDE a workspace sandbox. Starts `orca-ide serve` in the background
# and prints the recipe JSON it writes as the last line of stdout.
#
# ORCA_INSTANCE_ID makes each sandbox its own server identity even though all
# of them boot from one image. GH_TOKEN stays in the server's process
# environment (terminals inherit it, so gh and git work); it is not written out.
set -euo pipefail
: "${ORCA_PORT:?}" "${ORCA_PROJECT_ROOT:?}" "${ORCA_PAIRING_ADDRESS:?}" "${ORCA_INSTANCE_ID:?}"

log() { printf '[start-serve] %s\n' "$*" >&2; }
run_dir="${XDG_RUNTIME_DIR:-/tmp}/orca-vm"
mkdir -p "$run_dir"
recipe_file="$run_dir/recipe.json"
serve_log="$run_dir/serve.log"

[ -d "$ORCA_PROJECT_ROOT/.git" ] || { log "$ORCA_PROJECT_ROOT is not a git checkout"; exit 1; }
orca_bin="$(command -v orca-ide || true)"
[ -n "$orca_bin" ] || orca_bin=/opt/orca-server/bin/orca-ide
[ -x "$orca_bin" ] || { log "orca-ide is not installed; rebuild the base snapshot"; exit 1; }

if [ -n "${ORCA_GIT_USER_NAME:-}" ]; then git config --global user.name "$ORCA_GIT_USER_NAME"; fi
if [ -n "${ORCA_GIT_USER_EMAIL:-}" ]; then git config --global user.email "$ORCA_GIT_USER_EMAIL"; fi

# `orca-ide serve --recipe-json` is a launcher: it prints the recipe JSON and
# exits, leaving the server (orcad) running in its own session. So a server
# left over from before a resume cannot be found through the launcher's pid;
# orcad's own lock file names it.
orca_user_data="${ORCA_USER_DATA_PATH:-${XDG_CONFIG_HOME:-$HOME/.config}/orca}"
lock_file="$orca_user_data/orcad.lock"
running_server_pid() {
  local lock_pid
  [ -f "$lock_file" ] || return 0
  lock_pid="$(node -e '
    try {
      const pid = JSON.parse(require("node:fs").readFileSync(process.argv[1], "utf8")).pid;
      if (Number.isInteger(pid) && pid > 1) process.stdout.write(String(pid));
    } catch {}
  ' "$lock_file")"
  [ -n "$lock_pid" ] || return 0
  # A stale lock, a zombie or a reused pid has no orcad command line.
  if tr '\0' ' ' <"/proc/$lock_pid/cmdline" 2>/dev/null | grep -q 'orcad'; then
    printf '%s' "$lock_pid"
  fi
}

old_pid="$(running_server_pid)"
if [ -n "$old_pid" ]; then
  log "stopping the server already running here (pid $old_pid)"
  kill -TERM "$old_pid" 2>/dev/null || true
  for _ in $(seq 1 80); do
    [ -n "$(running_server_pid)" ] || break
    sleep 0.25
  done
  [ -z "$(running_server_pid)" ] || { log "the previous server (pid $old_pid) did not stop"; exit 1; }
fi
rm -f "$recipe_file" "$serve_log"

recipe_ready() {
  node -e 'JSON.parse(require("node:fs").readFileSync(process.argv[1], "utf8"))' "$recipe_file" >/dev/null 2>&1
}
emit_recipe() {
  # One line, so the caller can take the last line of stdout.
  node -e 'process.stdout.write(JSON.stringify(JSON.parse(require("node:fs").readFileSync(process.argv[1], "utf8"))) + "\n")' "$recipe_file"
  # The file holds the pairing code; the caller has it now.
  rm -f "$recipe_file"
}

export ORCA_INSTANCE_ID
unset ORCA_PAIRING_CODE ORCA_GIT_USER_NAME ORCA_GIT_USER_EMAIL
cd "$ORCA_PROJECT_ROOT"
nohup "$orca_bin" serve \
  --port "$ORCA_PORT" \
  --project-root "$ORCA_PROJECT_ROOT" \
  --pairing-address "$ORCA_PAIRING_ADDRESS" \
  --recipe-json >"$recipe_file" 2>"$serve_log" </dev/null &
launcher=$!

for _ in $(seq 1 240); do
  if recipe_ready; then
    emit_recipe
    exit 0
  fi
  if ! kill -0 "$launcher" 2>/dev/null; then
    # The launcher exits right after writing the JSON; look once more.
    if recipe_ready; then
      emit_recipe
      exit 0
    fi
    log "orca-ide serve exited before printing recipe JSON:"
    cat "$serve_log" >&2
    exit 1
  fi
  sleep 0.25
done
log "timed out waiting for recipe JSON from orca-ide serve:"
cat "$serve_log" >&2
kill -TERM "$launcher" 2>/dev/null || true
exit 1
