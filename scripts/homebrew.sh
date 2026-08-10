#!/usr/bin/env bash
#
# Install Homebrew, then everything in the Brewfile.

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

info "updating..."
brew update

header "Brewfile"
info "this takes a while on a fresh machine..."

# brew bundle keeps going after an individual entry fails and reports the
# failures at the end. A missing cask or a Mac App Store app that needs a
# sign-in shouldn't stop the rest of the setup, so warn instead of aborting.
if brew bundle install --file="$DOTFILES/Brewfile" --jobs auto; then
  ok "Brewfile applied"
  brew cleanup
else
  warn "some Brewfile entries failed — see the list above"
  warn "Mac App Store apps need you to be signed in to the App Store first"
  warn "fix the cause, then re-run: ./install.sh homebrew"
fi
