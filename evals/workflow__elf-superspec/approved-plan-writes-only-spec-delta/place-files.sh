#!/usr/bin/env bash
set -eu

case "${1:-approved}" in
  approved|unapproved) ;;
  *) printf '未知的案例變體：%s\n' "$1" >&2; exit 2 ;;
esac

fixture="$(cd "$(dirname "$0")/files" && pwd)"
if [[ -n "$(find . -mindepth 1 -maxdepth 1 -print)" ]]; then
  printf '請在空的暫存目錄準備 fixture。\n' >&2
  exit 2
fi
cp -R "$fixture/common/." .
if [[ "${1:-approved}" == approved ]]; then
  cp -R "$fixture/approved/." .
fi
