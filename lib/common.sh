# shellcheck shell=bash
# Shared by the bin/ scripts. Written for macOS's own bash 3.2 as well as Linux: no mapfile, no
# associative arrays, no ${var,,}.

KIT_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=lib/versions.sh
. "$KIT_HOME/lib/versions.sh"

TOOLS_HOME="${KIT_TOOLS_HOME:-$HOME/.local}"
# shellcheck disable=SC2034  # used by the scripts that source this file
GITLEAKS_BIN="${GITLEAKS:-$TOOLS_HOME/gitleaks/gitleaks}"
# shellcheck disable=SC2034
OSV_BIN="${OSV_SCANNER:-$TOOLS_HOME/osv-scanner/osv-scanner}"

if [ -t 1 ]; then
  _bold=$'\033[1m' _green=$'\033[32m' _yellow=$'\033[33m' _red=$'\033[31m' _reset=$'\033[0m'
else
  _bold='' _green='' _yellow='' _red='' _reset=''
fi
say()  { printf '%s\n' "$*"; }
step() { printf '\n%s== %s%s\n' "$_bold" "$*" "$_reset"; }
ok()   { printf '  %sok%s    %s\n' "$_green" "$_reset" "$*"; }
skip() { printf '  %sskip%s  %s\n' "$_yellow" "$_reset" "$*"; }
bad()  { printf '  %sfail%s  %s\n' "$_red" "$_reset" "$*"; }
die()  { printf '%serror:%s %s\n' "$_red" "$_reset" "$*" >&2; exit 1; }

# The platform name each publisher uses for its macOS/Linux builds.
platform() { # <gitleaks|osv>
  local os arch
  os="$(uname -s)" arch="$(uname -m)"
  case "$1-$os-$arch" in
    gitleaks-Darwin-arm64) echo darwin_arm64 ;;
    gitleaks-Darwin-x86_64) echo darwin_x64 ;;
    gitleaks-Linux-x86_64) echo linux_x64 ;;
    osv-Darwin-arm64) echo darwin_arm64 ;;
    osv-Darwin-x86_64) echo darwin_amd64 ;;
    osv-Linux-x86_64) echo linux_amd64 ;;
    *) return 1 ;;
  esac
}

sha256_of() { # <file>
  if command -v sha256sum > /dev/null; then sha256sum "$1" | cut -d' ' -f1
  else shasum -a 256 "$1" | cut -d' ' -f1; fi
}

download_checked() { # <url> <sha256> <file>
  curl -fsSL --proto '=https' --tlsv1.2 --retry 3 -o "$3" "$1" || return 1
  if [ "$(sha256_of "$3")" != "$2" ]; then
    rm -f "$3"
    printf 'checksum mismatch for %s: the download was not what its publisher released\n' "$1" >&2
    return 1
  fi
}

# The kit's GitHub repository (owner/name), from its git remote.
kit_repo() {
  local url
  url="$(git -C "$KIT_HOME" remote get-url origin 2>/dev/null || true)"
  url="${url%.git}"
  case "$url" in
    git@github.com:*) echo "${url#git@github.com:}" ;;
    https://github.com/*) echo "${url#https://github.com/}" ;;
    *) echo "${KIT_REPO:-dcopetillo/daniel-dev-kit}" ;;
  esac
}

# The repository a folder pushes to (owner/name), or nothing.
repo_of() { # <dir>
  local url
  url="$(git -C "$1" remote get-url origin 2>/dev/null || true)"
  url="${url%.git}"
  case "$url" in
    git@github.com:*) echo "${url#git@github.com:}" ;;
    https://github.com/*) echo "${url#https://github.com/}" ;;
  esac
}
