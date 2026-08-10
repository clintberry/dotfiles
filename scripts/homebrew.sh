#!/usr/bin/env bash
#
# Install Homebrew, then everything in the Brewfile.

# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

header "Homebrew"

if ! have brew; then
  info "installing Homebrew..."
  NONINTERACTIVE=1 /bin/bash -c \
    "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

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
