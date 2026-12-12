#!/usr/bin/env bash
# Run only in an approved Ubuntu test host session, as the intended user.
# Never invoked by a recipe. See ../README.md for the authorization boundaries.
set -euo pipefail
export LC_ALL=C

fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

check_platform() {
  [[ -r /etc/os-release ]] || fail 'Ubuntu required'
  # shellcheck source=/dev/null
  . /etc/os-release
  [[ $ID == ubuntu ]] && dpkg --compare-versions "$VERSION_ID" ge 24.04 ||
    fail 'Ubuntu 24.04 or newer required'
  case "$(dpkg --print-architecture)" in
    amd64|arm64) ;;
    *) fail 'amd64 or arm64 required' ;;
  esac
}

kvm_device() { [[ -c /dev/kvm ]]; }
kvm_access() { [[ -r /dev/kvm && -w /dev/kvm ]]; }
has_kvm_group() { id -nG "$@" | grep -Eq '(^|[[:space:]])kvm([[:space:]]|$)'; }
installed() { [[ $(dpkg-query -W -f='${Status}' "$1" 2>/dev/null) == 'install ok installed' ]]; }

# Refuse a package switch, a missing Docker repository, or an ambiguous origin.
official_candidate() {
  local version
  version=$(apt-cache policy "$1" | awk '$1 == "Candidate:" {print $2}')
  [[ -n $version && $version != '(none)' ]] || return 1
  apt-cache madison "$1" | awk -v v="$version" '
    $3 == v && $4 == "|" {
      if ($5 == "https://download.docker.com/linux/ubuntu") found=1
      else other=1
    }
    END {exit !(found && !other)}'
}

confirm_plan() {
  local answer
  [[ -t 0 ]] || fail 'Use an interactive terminal to review apt changes'
  read -r -p 'Apply the package plan above? Type yes: ' answer
  [[ $answer == yes ]] || fail 'Installation declined'
}

install_missing() {
  local pkg plan
  local -a missing=()
  for pkg in docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin docker-sbx; do
    installed "$pkg" || missing+=("$pkg")
  done
  if (( ! ${#missing[@]} )); then
    echo 'All packages already installed'
    return
  fi
  for pkg in docker.io docker-compose docker-compose-v2 docker-doc podman-docker containerd runc; do
    if installed "$pkg"; then fail "Conflicting package: $pkg. No automatic removal."; fi
  done
  for pkg in "${missing[@]}"; do
    official_candidate "$pkg" || fail "Check Docker official apt source and apt update for $pkg"
  done
  plan=$(apt-get -s --no-remove install "${missing[@]}") || fail 'apt simulation failed'
  printf '%s\n' "$plan"
  if grep -Eq '^(Remv |Inst [^ ]+ \[)' <<<"$plan"; then
    fail 'Existing package would be changed. Review manually.'
  fi
  confirm_plan
  sudo apt-get --no-remove install "${missing[@]}"
  for pkg in "${missing[@]}"; do
    installed "$pkg" || fail "Installation incomplete: $pkg"
  done
}

grant_kvm() {
  getent group kvm >/dev/null || fail 'Missing kvm group'
  if has_kvm_group "$account"; then
    echo 'Already a member of kvm'
  else
    sudo usermod -aG kvm "$account"
    has_kvm_group "$account" || fail 'kvm membership not recorded'
  fi
  if ! has_kvm_group; then echo 'Start a new login session as the target user before checking access.'; fi
}

check_host() {
  local errors=0
  if ! has_kvm_group "$account"; then
    echo 'Missing kvm membership. Review --grant-kvm.' >&2
    errors=1
  elif ! has_kvm_group; then
    echo 'Start a new login session to activate kvm.' >&2
    errors=1
  fi
  if ! kvm_access; then echo 'No read/write access to /dev/kvm' >&2; errors=1; fi
  # No daemon socket access or docker group membership required for this check.
  if ! dockerd --version || ! systemctl is-active docker.service; then
    echo 'Check Docker Engine installation/service' >&2
    errors=1
  fi
  if ! docker compose version; then echo 'Check Compose plugin' >&2; errors=1; fi
  if ! sbx version; then echo 'Check docker-sbx installation' >&2; errors=1; fi
  (( ! errors )) || fail 'Host prerequisites incomplete'
  sbx --no-input ls -q >/dev/null || fail 'Check sbx connection. If signed out, run sbx login yourself.'
  sbx --no-input policy ls || fail 'Check policy. Only the owner may initialize a missing policy.'
}

cleanup_smoke() {
  local rc=$? names
  trap - EXIT INT TERM HUP
  if [[ -z $owned ]]; then
    printf 'Creation unconfirmed: %s. Check ownership before manual cleanup.\n' "$candidate" >&2
  else
    if ! sbx --no-input rm --force "$owned" ||
       ! names=$(sbx --no-input ls -q) || grep -Fxq "$owned" <<<"$names"; then
      printf 'Cleanup unconfirmed: %s\n' "$owned" >&2
      if (( rc == 0 )); then rc=1; fi
    else
      echo "Removed $owned"
    fi
  fi
  exit "$rc"
}

new_uuid() { cat /proc/sys/kernel/random/uuid; }

smoke() {
  local shortcut rc=0
  shortcut=$(sbx --no-input settings get kit.shortcuts.shell)
  [[ -z $shortcut ]] || fail 'Custom shell shortcut; review first'
  candidate="elf-test-$(new_uuid)"
  owned=''
  trap cleanup_smoke EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  trap 'exit 129' HUP
  echo "Creating $candidate"
  sbx --no-input create --name "$candidate" --skills off --static-mcp none shell
  owned=$candidate
  echo "Created $owned"
  sbx --no-input policy ls "$owned" >/dev/null
  sbx --no-input exec "$owned" sh -c 'printf "shell ok\n"'
  sbx --no-input exec "$owned" sh -c 'exit 7' || rc=$?
  echo "expected=7 actual=$rc"
  [[ $rc == 7 ]] || fail 'Unexpected sandbox exit status'
}

main() {
  (( $# <= 1 )) || fail 'Choose one action'
  case "${1:---check}" in
    --help|-h) echo 'Usage: ubuntu-test-host.sh [--check|--install|--grant-kvm|--smoke]'; return ;;
    --check|--install|--grant-kvm|--smoke) ;;
    *) fail 'Unknown action. See --help.' ;;
  esac
  local uid
  uid=$(id -u)
  [[ $uid =~ ^[1-9][0-9]*$ ]] || fail 'Run as the non-root test account, never sudo the script'
  account=$(id -un)
  [[ -n $account && $account != -* ]] || fail 'Cannot determine target account'
  check_platform
  kvm_device || fail 'No /dev/kvm. Check hardware or nested virtualization first.'
  case "${1:---check}" in
    --install) install_missing ;;
    --grant-kvm) grant_kvm ;;
    --check) check_host ;;
    --smoke) check_host; smoke ;;
  esac
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then main "$@"; fi
