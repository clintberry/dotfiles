#!/usr/bin/env bash
#
# Oh My Zsh, the Powerlevel10k theme, and the tmux plugin manager.

# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

header "Oh My Zsh"

export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_CUSTOM="${ZSH_CUSTOM:-$ZSH/custom}"

if [[ -d "$ZSH" ]]; then
  skip "already installed"
else
  # KEEP_ZSHRC stops the installer from clobbering our symlinked ~/.zshrc.
  RUNZSH=no KEEP_ZSHRC=yes CHSH=no sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/HEAD/tools/install.sh)"
  ok "Oh My Zsh installed"
fi

# clone_if_missing <repo-url> <destination> [extra git args...]
clone_if_missing() {
  local url="$1" dest="$2"; shift 2
  if [[ -d "$dest" ]]; then
    skip "$(basename "$dest") already present"
  else
    git clone "$@" "$url" "$dest"
    ok "cloned $(basename "$dest")"
  fi
}

header "Zsh theme & plugins"
clone_if_missing https://github.com/romkatv/powerlevel10k.git \
  "$ZSH_CUSTOM/themes/powerlevel10k" --depth=1
clone_if_missing https://github.com/zsh-users/zsh-autosuggestions.git \
  "$ZSH_CUSTOM/plugins/zsh-autosuggestions" --depth=1
clone_if_missing https://github.com/zsh-users/zsh-syntax-highlighting.git \
  "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" --depth=1

header "tmux"
clone_if_missing https://github.com/tmux-plugins/tpm.git \
  "$HOME/.tmux/plugins/tpm" --depth=1
info "press prefix + I inside tmux to install the plugins"

header "Default shell"
if [[ "$SHELL" == */zsh ]]; then
  skip "zsh is already the default shell"
elif chsh -s /bin/zsh; then
  ok "default shell set to zsh"
else
  # chsh asks for a password and can be declined; not worth failing the run.
  warn "couldn't change the default shell — run: chsh -s /bin/zsh"
fi
