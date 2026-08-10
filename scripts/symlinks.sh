#!/usr/bin/env bash
#
# Link everything under home/ into $HOME, mirroring the directory structure.
# home/.ssh/config becomes ~/.ssh/config, and so on.

# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

header "Dotfile symlinks"

while IFS= read -r -d '' src; do
  rel="${src#"$DOTFILES"/home/}"
  link "$src" "$HOME/$rel"
done < <(find "$DOTFILES/home" -type f -not -name '.DS_Store' -print0)

# ssh is strict about permissions and refuses to use a world-readable config.
if [[ -d "$HOME/.ssh" ]]; then
  chmod 700 "$HOME/.ssh"
  # shellcheck disable=SC2088  # literal ~ is intentional in a display string
  ok "~/.ssh permissions set to 700"
fi
