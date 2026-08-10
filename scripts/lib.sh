#!/usr/bin/env bash
#
# Shared helpers. Sourced by install.sh and everything in scripts/.

set -euo pipefail

DOTFILES="${DOTFILES:-$HOME/.dotfiles}"

if [[ -t 1 ]]; then
  _bold=$(tput bold); _dim=$(tput dim); _red=$(tput setaf 1)
  _green=$(tput setaf 2); _yellow=$(tput setaf 3); _blue=$(tput setaf 4)
  _reset=$(tput sgr0)
else
  _bold=""; _dim=""; _red=""; _green=""; _yellow=""; _blue=""; _reset=""
fi

header() { printf '\n%s==> %s%s\n' "$_bold$_blue" "$*" "$_reset"; }
info()   { printf '    %s\n' "$*"; }
ok()     { printf '    %s✓%s %s\n' "$_green" "$_reset" "$*"; }
skip()   { printf '    %s·%s %s\n' "$_dim" "$_reset" "$*"; }
warn()   { printf '    %s!%s %s\n' "$_yellow" "$_reset" "$*"; }
die()    { printf '    %s✗ %s%s\n' "$_red" "$*" "$_reset" >&2; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

# link <source-in-repo> <target-path>
#
# Idempotent: correct link is left alone, an existing file is backed up once,
# a stale link is replaced.
link() {
  local src="$1" dest="$2"

  [[ -e "$src" ]] || die "link source missing: $src"
  mkdir -p "$(dirname "$dest")"

  if [[ -L "$dest" ]]; then
    if [[ "$(readlink "$dest")" == "$src" ]]; then
      skip "${dest/#$HOME/\~} already linked"
      return
    fi
    rm "$dest"
  elif [[ -e "$dest" ]]; then
    local backup="$dest.backup"
    local n=1
    while [[ -e "$backup" ]]; do
      backup="$dest.backup.$n"
      n=$((n + 1))
    done
    mv "$dest" "$backup"
    warn "backed up existing ${dest/#$HOME/\~} -> $(basename "$backup")"
  fi

  ln -s "$src" "$dest"
  ok "${dest/#$HOME/\~} -> ${src/#$DOTFILES/\$DOTFILES}"
}
