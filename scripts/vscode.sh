#!/usr/bin/env bash
#
# Link VS Code settings, keybindings, and snippets.
# Extensions are handled by the `vscode` entries in the Brewfile.

# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

header "VS Code"

user_dir="$HOME/Library/Application Support/Code/User"

if [[ ! -d "$(dirname "$user_dir")" ]]; then
  warn "VS Code isn't installed yet — run ./install.sh homebrew first"
  exit 0
fi

mkdir -p "$user_dir"

for file in settings.json keybindings.json; do
  [[ -f "$DOTFILES/vscode/$file" ]] || continue
  link "$DOTFILES/vscode/$file" "$user_dir/$file"
done

mkdir -p "$user_dir/snippets"
for snippet in "$DOTFILES"/vscode/snippets/*.code-snippets; do
  [[ -e "$snippet" ]] || continue
  link "$snippet" "$user_dir/snippets/$(basename "$snippet")"
done
