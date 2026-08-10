#!/usr/bin/env bash
#
# Write ~/.gitconfig.local, which holds the identity that home/.gitconfig
# includes. It lives outside the repo because this repo is public.

# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

header "Git identity"

target="$HOME/.gitconfig.local"

if [[ -e "$target" ]]; then
  # shellcheck disable=SC2088  # literal ~ is intentional in a display string
  skip "~/.gitconfig.local already exists"
  info "edit it directly to change your name, email, or signing key"
  exit 0
fi

name="${GIT_NAME:-}"
email="${GIT_EMAIL:-}"
signing_key="${GIT_SIGNING_KEY:-}"

if [[ -z "$name" || -z "$email" ]]; then
  if [[ ! -t 0 ]]; then
    warn "no TTY and GIT_NAME/GIT_EMAIL not set — skipping"
    warn "create ~/.gitconfig.local by hand, or re-run: ./install.sh git"
    exit 0
  fi
  [[ -n "$name" ]]  || read -r -p "    Git name: " name
  [[ -n "$email" ]] || read -r -p "    Git email: " email
fi

# Commit signing uses the SSH key 1Password exposes through its agent. Grab the
# public key from the agent if it's already running; otherwise leave it blank
# and let the user fill it in once 1Password is set up.
if [[ -z "$signing_key" ]] && have ssh-add; then
  signing_key=$(ssh-add -L 2>/dev/null | head -1 || true)
  [[ "$signing_key" == ssh-* ]] || signing_key=""
fi

umask 077
cat > "$target" <<EOF
# Machine-local git identity. Not tracked in the dotfiles repo.
[user]
	name = $name
	email = $email
EOF

# Signing stays here rather than in the tracked .gitconfig: turning gpgsign on
# without a key makes every commit fail.
if [[ -n "$signing_key" ]]; then
  cat >> "$target" <<EOF
	signingkey = $signing_key

[commit]
	gpgsign = true
EOF
  ok "signing key taken from the running ssh-agent; commit signing enabled"
else
  cat >> "$target" <<EOF

# Enable commit signing once 1Password's SSH agent is running:
#   ssh-add -L | head -1
# then paste the key below and uncomment both sections.
#[user]
#	signingkey = ssh-ed25519 AAAA...
#[commit]
#	gpgsign = true
EOF
  warn "no signing key found — commit signing left off"
  info "instructions are in ~/.gitconfig.local"
fi

ok "wrote ~/.gitconfig.local"
