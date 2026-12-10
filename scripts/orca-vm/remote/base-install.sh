#!/usr/bin/env bash
# Runs INSIDE the build sandbox (Linux), uploaded by vercel-base-snapshot.sh.
# Installs everything a workspace needs, then clones the repo. It must never
# start `orca-ide serve`: the first start writes the server identity, and a
# snapshot taken after that would give every workspace the same pairing keys.
#
# Inputs (environment): ORCA_SERVER_VERSION, ORCA_SERVER_SHA256_X64,
# ORCA_SERVER_SHA256_ARM64, SKILLSHARE_VERSION, ORCA_REPO_URL, ORCA_REPO_REF,
# ORCA_PROJECT_ROOT, GH_TOKEN (used in memory only, never written to disk).
set -euo pipefail

: "${ORCA_SERVER_VERSION:?}" "${ORCA_SERVER_SHA256_X64:?}" "${ORCA_SERVER_SHA256_ARM64:?}"
: "${SKILLSHARE_VERSION:?}" "${ORCA_REPO_URL:?}" "${ORCA_REPO_REF:?}" "${ORCA_PROJECT_ROOT:?}"

log() { printf '[base-install] %s\n' "$*" >&2; }
exec 1>&2 # nothing from this script belongs on stdout

SUDO=""
[ "$(id -u)" -eq 0 ] || SUDO="sudo"

case "$(uname -m)" in
  x86_64) orca_arch=x64 skillshare_arch=amd64 orca_sha="$ORCA_SERVER_SHA256_X64" ;;
  aarch64 | arm64) orca_arch=arm64 skillshare_arch=arm64 orca_sha="$ORCA_SERVER_SHA256_ARM64" ;;
  *) log "unsupported architecture: $(uname -m)"; exit 1 ;;
esac

log "installing packages"
# The Vercel Sandbox default image was Ubuntu 26.04 (apt) with git, gh, node,
# python3 and curl already present when probed on 2026-12-10. dnf is kept for
# Amazon Linux images. Only what is missing gets installed.
if command -v apt-get >/dev/null 2>&1; then
  apt_missing=""
  for pair in git:git tar:tar gzip:gzip python3:python3 find:findutils which:debianutils ps:procps curl:curl sha256sum:coreutils; do
    command -v "${pair%%:*}" >/dev/null 2>&1 || apt_missing="$apt_missing ${pair#*:}"
  done
  command -v node >/dev/null 2>&1 && command -v npm >/dev/null 2>&1 || apt_missing="$apt_missing nodejs npm"
  # Everything but gh first: adding gh's apt source below needs curl and CA
  # certificates, which a bare image may not have yet.
  if [ -n "$apt_missing" ]; then
    $SUDO apt-get update
    # shellcheck disable=SC2086 # a word-split package list is intended
    $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates $apt_missing
  fi
  if ! command -v gh >/dev/null 2>&1; then
    $SUDO mkdir -p -m 755 /etc/apt/keyrings
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg |
      $SUDO tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null
    $SUDO chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
    printf 'deb [arch=%s signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main\n' \
      "$(dpkg --print-architecture)" | $SUDO tee /etc/apt/sources.list.d/github-cli.list >/dev/null
    $SUDO apt-get update
    $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends gh
  fi
elif command -v dnf >/dev/null 2>&1; then
  $SUDO dnf install -y git tar gzip python3 findutils which procps-ng 'dnf-command(config-manager)'
  command -v curl >/dev/null 2>&1 || $SUDO dnf install -y curl-minimal
  command -v node >/dev/null 2>&1 || $SUDO dnf install -y nodejs npm
  if ! command -v gh >/dev/null 2>&1; then
    $SUDO dnf config-manager --add-repo https://cli.github.com/packages/rpm/gh-cli.repo
    $SUDO dnf install -y gh
  fi
else
  log "this script supports apt-based (Ubuntu) and dnf-based (Amazon Linux) images only"
  exit 1
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

log "installing Orca server $ORCA_SERVER_VERSION ($orca_arch)"
orca_tar="orca-server-linux-$orca_arch.tar.gz"
curl -fsSL -o "$work/$orca_tar" \
  "https://github.com/stablyai/orca/releases/download/v$ORCA_SERVER_VERSION/$orca_tar"
printf '%s  %s\n' "$orca_sha" "$work/$orca_tar" | sha256sum --check --strict -
$SUDO rm -rf /opt/orca-server
$SUDO mkdir -p /opt/orca-server
$SUDO tar -xzf "$work/$orca_tar" -C /opt/orca-server --strip-components=1
$SUDO ln -sf /opt/orca-server/bin/orca-ide /usr/local/bin/orca-ide
[ -x /opt/orca-server/bin/orca-ide ] || { log "orca-ide missing after unpack"; exit 1; }

log "installing skillshare $SKILLSHARE_VERSION ($skillshare_arch)"
ss_tar="skillshare_${SKILLSHARE_VERSION}_linux_${skillshare_arch}.tar.gz"
ss_base="https://github.com/runkids/skillshare/releases/download/v$SKILLSHARE_VERSION"
curl -fsSL -o "$work/$ss_tar" "$ss_base/$ss_tar"
curl -fsSL -o "$work/checksums.txt" "$ss_base/checksums.txt"
(cd "$work" && grep -F " $ss_tar" checksums.txt | sha256sum --check --strict -)
tar -xzf "$work/$ss_tar" -C "$work" skillshare
$SUDO install -m 0755 "$work/skillshare" /usr/local/bin/skillshare

log "installing Claude Code CLI"
if ! npm install -g @anthropic-ai/claude-code; then
  $SUDO env "PATH=$PATH" npm install -g @anthropic-ai/claude-code
fi

log "configuring git"
# git asks gh for credentials, and gh reads GH_TOKEN from the process
# environment. No token is stored in the image.
git config --global --replace-all credential.https://github.com.helper ''
git config --global --add credential.https://github.com.helper '!gh auth git-credential'
git config --global init.defaultBranch main

log "cloning $ORCA_REPO_URL ($ORCA_REPO_REF) into $ORCA_PROJECT_ROOT"
[ -n "${GH_TOKEN:-}" ] || { log "GH_TOKEN is empty; cannot clone a private repo"; exit 1; }
export GH_TOKEN GIT_TERMINAL_PROMPT=0
rm -rf "$ORCA_PROJECT_ROOT"
mkdir -p "$(dirname "$ORCA_PROJECT_ROOT")"
git clone --branch "$ORCA_REPO_REF" "$ORCA_REPO_URL" "$ORCA_PROJECT_ROOT"

log "installing git-guard (blocks pushes to release / main / dev)"
(cd "$ORCA_PROJECT_ROOT" && sh scripts/git-guard/install.sh)

log "smoke check"
git --version
gh --version | head -1
node --version
python3 --version
skillshare version 2>/dev/null | head -1 || skillshare --version
claude --version
bash -c '[ "${BASH_VERSINFO[0]}" -ge 4 ]' || { log "bash 4+ is required by scripts/validate.sh"; exit 1; }
git -C "$ORCA_PROJECT_ROOT" rev-parse HEAD

# Refuse to hand back a machine that already holds an Orca server identity.
orca_user_data="${ORCA_USER_DATA_PATH:-${XDG_CONFIG_HOME:-$HOME/.config}/orca}"
if [ -e "$orca_user_data" ]; then
  log "Orca user data exists at $orca_user_data: the server has run here; do not snapshot this machine"
  exit 1
fi
log "done"
