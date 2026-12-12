#!/usr/bin/env bash
# Bash 4+. Fake external commands only. Never calls a daemon, apt or sudo.
set -euo pipefail
cd "$(dirname "$0")"
source ./ubuntu-test-host.sh
tmp=$(mktemp -d)
trap 'rm -f "$tmp/log" "$tmp/out"; rmdir "$tmp"' EXIT
log() { printf '%s\n' "$*" >>"$tmp/log"; }
new_uuid() { echo 00000000-0000-4000-8000-000000000001; }
confirm_plan() { [[ $scenario != declined ]] || fail declined; }
check_platform() { [[ $scenario != unsupported ]] || fail unsupported; }
kvm_device() { [[ $scenario != no_device ]]; }
kvm_access() { [[ $scenario != no_access ]]; }
id() {
  case "$1" in
    -u) if [[ $scenario == root ]]; then echo 0; else echo 1000; fi ;;
    -un) echo tester ;;
    -nG)
      if [[ $scenario == needs_group ]] && ! grep -q usermod "$tmp/log"; then
        echo users
      elif [[ $scenario == stale && $# == 1 ]]; then echo users
      else echo 'users kvm'; fi ;;
  esac
}
getent() { [[ $* == 'group kvm' && $scenario != missing_group ]]; }
dpkg-query() {
  case "$3" in
    docker-sbx)
      case "$scenario" in
        missing|fresh|wrong_repo|upgrade|conflict|sudo_failed|declined|no_candidate|ambiguous) grep -q '^sudo apt-get' "$tmp/log" || return 1 ;;
      esac ;;
    docker-ce|docker-ce-cli|docker-buildx-plugin|containerd.io|docker-compose-plugin)
      if [[ $scenario == fresh ]]; then grep -q '^sudo apt-get' "$tmp/log" || return 1; fi ;;
    docker.io) [[ $scenario == conflict ]] || return 1 ;;
    *) return 1 ;;
  esac
  echo 'install ok installed'
}
apt-cache() {
  if [[ $1 == policy && $scenario == no_candidate ]]; then echo '  Candidate: (none)'
  elif [[ $1 == policy ]]; then echo '  Candidate: 1'
  elif [[ $scenario == ambiguous ]]; then
    echo "$2 | 1 | https://download.docker.com/linux/ubuntu stable"
    echo "$2 | 1 | https://example.invalid stable"
  elif [[ $scenario == wrong_repo ]]; then echo "$2 | 1 | https://example.invalid stable"
  else echo "$2 | 1 | https://download.docker.com/linux/ubuntu stable"; fi
}
apt-get() {
  [[ $1 == -s ]] || return 99
  log "simulate $*"
  if [[ $scenario == upgrade ]]; then echo 'Inst dependency [1] (2 repo)'; else echo 'Inst docker-sbx (1 repo)'; fi
}
sudo() { log "sudo $*"; [[ $scenario != sudo_failed ]]; }
dockerd() { [[ $* == --version ]]; }
docker() { [[ $* == 'compose version' && $scenario != no_compose ]]; }
systemctl() { [[ $* == 'is-active docker.service' && $scenario != stopped ]]; }
sbx() {
  log "sbx $*"
  case "$*" in
    version) [[ $scenario != no_sbx ]] ;;
    '--no-input ls -q')
      [[ $scenario != signed_out ]] || return 1
      if [[ $scenario == ls_failed ]] && grep -q 'rm --force' "$tmp/log"; then return 1; fi
      echo another-sandbox
      if [[ $scenario == retained ]] && grep -q 'rm --force' "$tmp/log"; then echo "$owned"; fi ;;
    '--no-input policy ls'*) [[ $scenario != no_policy ]] ;;
    '--no-input settings get kit.shortcuts.shell') if [[ $scenario == shortcut ]]; then echo custom; fi ;;
    '--no-input create --name elf-test-'*) [[ $scenario != collision ]] ;;
    '--no-input exec '*)
      if [[ ${!#} == 'exit 7' ]]; then
        [[ $scenario == wrong_exit ]] && return 9
        return 7
      fi
      [[ $scenario != exec_failed ]] || return 125 ;;
    '--no-input rm --force elf-test-'*) [[ $scenario != rm_failed ]] ;;
    *) return 99 ;;
  esac
}
passed=0
run_case() {
  local scenario=$1 expected=$2 rc
  shift 2
  : >"$tmp/log"
  set +e
  (trap - EXIT; set -e; main "$@") >"$tmp/out" 2>&1
  rc=$?
  set -e
  if [[ $rc != "$expected" ]] || grep -Eq 'usermod .*docker|--cloud|policy init|sudo sbx| reset| prune|rm .*another-sandbox' "$tmp/log"; then
    cat "$tmp/out" "$tmp/log"
    fail "$scenario expected=$expected actual=$rc"
  fi
  case "$scenario" in
    missing|sudo_failed) grep -Fxq 'sudo apt-get --no-remove install docker-sbx' "$tmp/log" ;;
    fresh) grep -Fxq 'sudo apt-get --no-remove install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin docker-sbx' "$tmp/log" ;;
    needs_group) grep -Fxq 'sudo usermod -aG kvm tester' "$tmp/log" ;;
    *) if grep -q '^sudo ' "$tmp/log"; then fail "unexpected sudo: $scenario"; fi ;;
  esac
  case "$scenario" in
    collision) grep -q 'Creation unconfirmed: elf-test-' "$tmp/out"
      if grep -q 'rm --force' "$tmp/log"; then fail 'collision cleanup'; fi ;;
    smoke|exec_failed|wrong_exit|rm_failed|retained|ls_failed)
      created=$(awk '/^sbx --no-input create /{print $5}' "$tmp/log")
      [[ -n $created ]] && grep -Fxq "sbx --no-input rm --force $created" "$tmp/log" || fail 'cleanup target' ;;
    *) if grep -q 'rm --force' "$tmp/log"; then fail "unexpected cleanup: $scenario"; fi ;;
  esac
  echo "PASS $scenario rc=$rc"
  passed=$((passed+1))
}
run_case healthy 0
run_case root 1 --install
run_case unsupported 1 --install
run_case no_device 1 --grant-kvm
run_case invalid 1 --invalid
run_case multiple 1 --install --grant-kvm
run_case installed 0 --install
run_case missing 0 --install
run_case fresh 0 --install
for c in wrong_repo upgrade conflict sudo_failed declined no_candidate ambiguous; do run_case "$c" 1 --install; done
run_case needs_group 0 --grant-kvm
run_case already_member 0 --grant-kvm
run_case missing_group 1 --grant-kvm
for c in stale no_access no_compose stopped no_sbx signed_out no_policy shortcut collision wrong_exit rm_failed retained ls_failed; do
  run_case "$c" 1 --smoke
done
run_case exec_failed 125 --smoke
run_case smoke 0 --smoke
echo "$passed passed, 0 failed, 0 skipped"
