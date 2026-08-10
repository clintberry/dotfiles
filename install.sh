#!/usr/bin/env bash
#
# Set up a Mac from scratch.
#
#   ./install.sh              run every step
#   ./install.sh brew zsh     run only the named steps
#   ./install.sh --list       show available steps
#
# Every step is idempotent — safe to re-run any time.

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export DOTFILES

# shellcheck source=scripts/lib.sh
source "$DOTFILES/scripts/lib.sh"

STEPS=(xcode homebrew symlinks git zsh vscode macos)

usage() {
  cat <<EOF
Usage: ./install.sh [step ...]

Steps:
  xcode      Xcode Command Line Tools
  homebrew   Homebrew + everything in the Brewfile (apps, CLI, VS Code extensions)
             also accepted as: brew
  symlinks   Link dotfiles from this repo into \$HOME
  git        Write ~/.gitconfig.local with your identity
  zsh        Oh My Zsh, Powerlevel10k, tmux plugin manager
  vscode     Link VS Code settings, keybindings, and snippets
  macos      Apply macOS system defaults
             asks for sudo once to set energy, time zone, and software update

With no arguments, all steps run in the order above.

Environment:
  GIT_NAME, GIT_EMAIL, GIT_SIGNING_KEY   skip the prompts in the git step
  COMPUTER_NAME                          set the machine name in the macos step
EOF
}

run_step() {
  local step="$1"
  case "$step" in
    xcode)          step_xcode ;;
    homebrew|brew)  bash "$DOTFILES/scripts/homebrew.sh" ;;
    symlinks) bash "$DOTFILES/scripts/symlinks.sh" ;;
    git)      bash "$DOTFILES/scripts/git.sh" ;;
    zsh)      bash "$DOTFILES/scripts/zsh.sh" ;;
    vscode)   bash "$DOTFILES/scripts/vscode.sh" ;;
    macos)    bash "$DOTFILES/scripts/macos.sh" ;;
    *)        die "unknown step: $step (try --list)" ;;
  esac
}

step_xcode() {
  header "Xcode Command Line Tools"
  if xcode-select -p >/dev/null 2>&1; then
    skip "already installed"
    return
  fi
  info "A dialog will open — accept it, then re-run this script."
  xcode-select --install || true
  die "waiting on Xcode Command Line Tools"
}

main() {
  case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    --list)    printf '%s\n' "${STEPS[@]}"; exit 0 ;;
  esac

  [[ "$(uname -s)" == "Darwin" ]] || die "this setup is macOS only"

  local steps=("${STEPS[@]}")
  if [[ $# -gt 0 ]]; then
    steps=("$@")
  fi

  printf '%s\n' "${_bold}Setting up your Mac${_reset}"
  info "dotfiles: $DOTFILES"

  for step in "${steps[@]}"; do
    run_step "$step"
  done

  header "Done"
  cat <<EOF
    Remaining manual steps:

      1. Sign in to 1Password, then enable Settings → Developer → "Use the SSH agent".
      2. Run: gh auth login
      3. Sign in to Raycast — Cloud Sync restores its settings and extensions.
      4. Sign in to the App Store if the 'mas' apps were skipped, then:
         ./install.sh homebrew
      5. Restart, or log out and back in, for all macOS defaults to take effect.

    Open a new terminal to pick up the new shell config.
EOF
}

main "$@"
