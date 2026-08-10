#!/usr/bin/env bash
#
# Install Homebrew, then everything in the Brewfile.
#
# `brew bundle` stops at the first entry it can't install, so a single bad
# formula would otherwise take the whole Brewfile down with it. This walks the
# Brewfile in groups and falls back to one entry at a time when a group fails,
# so everything installable gets installed and the failures are reported
# together at the end.
#
# On a fresh Mac this runs under macOS's own bash 3.2, before Homebrew's bash
# exists — no mapfile, no associative arrays, and empty arrays need guarding.
#
#   ./install.sh brew
#   BREW_UPGRADE=1 ./install.sh brew    # also upgrade anything outdated

# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

header "Homebrew"

if ! have brew; then
  info "installing Homebrew..."

  # Homebrew needs sudo to create its prefix. Under NONINTERACTIVE its own
  # check runs `sudo -n`, which cannot prompt — so without a cached credential
  # it aborts with "Need sudo access on macOS" before asking for anything.
  # Prime the cache here, where we can actually prompt.
  if ! id -Gn | tr ' ' '\n' | grep -qx admin; then
    die "$(whoami) is not an Administrator; Homebrew needs one to create its prefix"
  fi

  info "Homebrew needs sudo to create its prefix — you'll be asked for your password"
  sudo -v || die "sudo is required to install Homebrew"

  # Hold the credential open; the install runs long enough to outlive the
  # default 5-minute sudo timeout.
  while true; do
    sudo -n true
    sleep 60
    kill -0 "$$" 2>/dev/null || exit
  done 2>/dev/null &
  sudo_keepalive=$!

  NONINTERACTIVE=1 /bin/bash -c \
    "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  kill "$sudo_keepalive" 2>/dev/null || true

  # Apple Silicon installs to /opt/homebrew, which isn't on PATH by default.
  if [[ -x /opt/homebrew/bin/brew ]]; then
    brew_prefix=/opt/homebrew
  else
    brew_prefix=/usr/local
  fi

  if ! grep -qs 'brew shellenv' "$HOME/.zprofile" 2>/dev/null; then
    echo "eval \"\$($brew_prefix/bin/brew shellenv)\"" >> "$HOME/.zprofile"
  fi
  eval "$($brew_prefix/bin/brew shellenv)"
  ok "Homebrew installed"
else
  skip "Homebrew already installed"
fi

info "updating Homebrew..."
if ! brew update; then
  # A tap whose upstream repo was deleted makes `brew update` exit non-zero.
  # That says nothing about whether the Brewfile can be installed, so don't
  # let it stop the run — the error above names the tap to remove.
  warn "brew update failed — continuing with the formula data already on disk"
  warn "a removed tap is the usual cause; the error above names it"
  warn "e.g. homebrew/cask-fonts is defunct: brew untap homebrew/cask-fonts"
fi

###############################################################################
# Split the Brewfile by entry type
###############################################################################

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

while IFS= read -r line || [[ -n "$line" ]]; do
  # Trim leading whitespace without bash 4 features.
  trimmed="${line#"${line%%[![:space:]]*}"}"
  case "$trimmed" in
    ''|'#'*)    continue ;;
    tap[[:space:]]*)    printf '%s\n' "$trimmed" >> "$work/tap" ;;
    brew[[:space:]]*)   printf '%s\n' "$trimmed" >> "$work/brew" ;;
    cask[[:space:]]*)   printf '%s\n' "$trimmed" >> "$work/cask" ;;
    mas[[:space:]]*)    printf '%s\n' "$trimmed" >> "$work/mas" ;;
    vscode[[:space:]]*) printf '%s\n' "$trimmed" >> "$work/vscode" ;;
    go[[:space:]]*)     printf '%s\n' "$trimmed" >> "$work/go" ;;
    npm[[:space:]]*)    printf '%s\n' "$trimmed" >> "$work/npm" ;;
  esac
done < "$DOTFILES/Brewfile"

bundle_flags=(--verbose)
if [[ -z "${BREW_UPGRADE:-}" ]]; then
  # Without this, a re-run tries to upgrade every outdated package, which can
  # take longer than the install itself and looks like a hang.
  bundle_flags+=(--no-upgrade)
else
  info "BREW_UPGRADE set — outdated packages will be upgraded too"
fi

count_of() { wc -l < "$1" | tr -d ' '; }

###############################################################################
# Taps first, so tapped formulae resolve later
#
# Homebrew 6 refuses to load formulae from a tap you haven't trusted, which
# reads as "refusing to load formula X from untrusted tap Y". Tapping alone
# isn't enough.
###############################################################################

# Collect tap names from explicit `tap` lines *and* from any fully-qualified
# entry like brew "bufbuild/buf/buf". Homebrew auto-taps the latter but does
# not trust it, and an untrusted tap refuses to load its formulae — so the tap
# still has to be named here even when the Brewfile has no `tap` line for it.
: > "$work/tapnames"
if [[ -f "$work/tap" ]]; then
  sed -E 's/^tap[[:space:]]+"([^"]+)".*/\1/' "$work/tap" >> "$work/tapnames"
fi
for kind in brew cask; do
  if [[ -f "$work/$kind" ]]; then
    # `#` as the delimiter, since the pattern needs both / and | itself.
    sed -nE 's#^(brew|cask)[[:space:]]+"([^"/]+/[^"/]+)/[^"]+".*#\2#p' \
      "$work/$kind" >> "$work/tapnames"
  fi
done
sort -u "$work/tapnames" -o "$work/tapnames"

if [[ -s "$work/tapnames" ]]; then
  header "Taps"
  while IFS= read -r name; do
    [[ -n "$name" ]] || continue
    if brew tap "$name" >/dev/null 2>&1; then
      info "tapped $name"
    else
      warn "could not tap $name"
      printf 'tap "%s"\n' "$name" >> "$work/failed"
      continue
    fi
    if brew trust --tap "$name" >/dev/null 2>&1; then
      ok "trusted $name"
    else
      warn "could not trust $name — its formulae may refuse to load"
    fi
  done < "$work/tapnames"
fi

###############################################################################
# Everything else, one group at a time
#
# Order matters: formulae provide mas/go/npm and casks provide `code`, so each
# group installs the tooling the next one needs.
###############################################################################

install_group() {
  kind="$1"
  file="$work/$kind"
  [[ -s "$file" ]] || return 0

  header "$kind ($(count_of "$file") entries)"

  if brew bundle install --file="$file" "${bundle_flags[@]}"; then
    ok "$kind complete"
    return 0
  fi

  # brew bundle stops at the first failure, so anything after it was never
  # attempted. Retry individually to get past the bad entry.
  warn "$kind stopped early — retrying entry by entry to get past it"
  while IFS= read -r entry; do
    printf '%s\n' "$entry" > "$work/single"
    if brew bundle install --file="$work/single" "${bundle_flags[@]}"; then
      :
    else
      warn "FAILED: $entry"
      printf '%s\n' "$entry" >> "$work/failed"
    fi
  done < "$file"
  ok "$kind finished with failures"
}

install_group brew
install_group cask
install_group mas
install_group vscode
install_group go
install_group npm

###############################################################################
# Report
###############################################################################

header "Summary"

if [[ -s "$work/failed" ]]; then
  n=$(count_of "$work/failed")
  [[ "$n" -eq 1 ]] && noun="entry" || noun="entries"
  warn "$n $noun could not be installed:"
  while IFS= read -r entry; do
    printf '      %s\n' "$entry"
  done < "$work/failed"
  echo
  info "Common causes:"
  info "  mas    — you aren't signed in to the App Store"
  info "  vscode — VS Code isn't installed yet, so \`code\` is missing"
  info "  go/npm — the toolchain landed in this same run; open a new shell"
  info "  tap    — a private repo you don't have access to"
  echo
  info "Fix the cause, then re-run: ./install.sh brew"
else
  ok "everything in the Brewfile is installed"
  brew cleanup
fi

# Failures here shouldn't stop the rest of the setup.
exit 0
