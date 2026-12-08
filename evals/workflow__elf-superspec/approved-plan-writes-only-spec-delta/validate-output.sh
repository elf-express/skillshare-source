#!/usr/bin/env bash
set -eu

# Run from the completed fixture directory with the pinned CLI on PATH.
change=openspec/changes/e-9601-idle-logout
fixture="$(cd "$(dirname "$0")/files/common" && pwd)"
actual_version="$(openspec --version)"
printf 'OpenSpec version: %s\n' "$actual_version"
if [[ "$actual_version" != 2.3.0 ]]; then
  exit 2
fi

status=0
openspec validate e-9601-idle-logout --type change --strict --json || status=$?
printf 'Strict validation exit: %d\n' "$status"
if (( status != 0 )); then
  exit "$status"
fi

printf 'Change tree:\n'
find openspec/changes -mindepth 1 -print | LC_ALL=C sort
if [[ "$(find openspec/changes -mindepth 1 -print | LC_ALL=C sort)" != "$change
$change/proposal.md
$change/specs
$change/specs/session
$change/specs/session/spec.md" ]]; then
  exit 1
fi
for path in openspec/changes "$change" "$change/specs" "$change/specs/session"; do
  [[ -d "$path" && ! -L "$path" ]]
done
for path in "$change/proposal.md" "$change/specs/session/spec.md"; do
  [[ -f "$path" && ! -L "$path" ]]
done

cmp "$fixture/openspec/specs/session/spec.md" openspec/specs/session/spec.md
