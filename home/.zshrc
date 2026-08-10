# Symlinked from ~/.dotfiles/home/.zshrc
#
# Machine-specific settings belong in ~/.zshrc.local, which is sourced at the
# end and never tracked. Tool installers that append to this file are writing
# to the repo — move anything they add into ~/.zshrc.local.

# Powerlevel10k's instant prompt. This has to stay near the top, and anything
# that prints output or asks for input has to go above it.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

###############################################################################
# Oh My Zsh
###############################################################################

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(
  git
  brew
  docker
  golang
  node
  tmux
  vscode
  vi-mode
  kubectl
  fluxcd
  aws
  zsh-autosuggestions
  zsh-syntax-highlighting   # keep last — it wraps the widgets above it
)

source "$ZSH/oh-my-zsh.sh"
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

###############################################################################
# Environment
###############################################################################

export EDITOR="code --wait"
export GPG_TTY=$TTY

# typeset -U drops duplicates, so re-sourcing this file won't grow $PATH.
typeset -U path PATH

export GOPATH="$HOME/go"
export GOPRIVATE="github.com/kollalabs"

path=(
  "$GOPATH/bin"       # go install
  "$HOME/.local/bin"  # uv, pipx
  /usr/local/sbin
  $path
)

###############################################################################
# Tools
###############################################################################

# Google Cloud SDK, from the gcloud-cli cask.
if [[ -n "$HOMEBREW_PREFIX" && -d "$HOMEBREW_PREFIX/share/google-cloud-sdk" ]]; then
  source "$HOMEBREW_PREFIX/share/google-cloud-sdk/path.zsh.inc"
  source "$HOMEBREW_PREFIX/share/google-cloud-sdk/completion.zsh.inc"
fi

export NVM_DIR="$HOME/.nvm"
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
[[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"

# uv / pipx shims
[[ -f "$HOME/.local/bin/env" ]] && source "$HOME/.local/bin/env"

###############################################################################
# History
###############################################################################

# Each terminal keeps its own history rather than interleaving every session.
unsetopt share_history

###############################################################################
# Aliases
###############################################################################

alias python=python3
alias pip=pip3

# The kubectl plugin takes `k`; kc is less likely to collide.
unalias k 2>/dev/null || true
alias kc=kubectl

###############################################################################
# Machine-local overrides — keep this last
###############################################################################

[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
