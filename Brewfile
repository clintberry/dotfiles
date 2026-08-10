# vim:ft=ruby:
#
# Everything installed by `brew bundle`. Run `./install.sh brew` to apply.
#
# To see what would be removed if you pruned to exactly this list:
#   brew bundle cleanup --file=Brewfile
#
# Comment out anything you don't want on a new machine before the first run.

###############################################################################
# Taps
###############################################################################

tap "airbytehq/tap"
tap "bufbuild/buf"
tap "cloudquery/tap"
tap "supabase/tap"

###############################################################################
# Core CLI
###############################################################################

brew "bash"       # macOS ships an ancient bash; this is v5
brew "coreutils"
brew "curl"
brew "wget"
brew "jq"
brew "git"
brew "gh"
brew "gnupg"
brew "tmux"
brew "watch"
brew "sevenzip"
brew "shellcheck"
brew "mas"        # Mac App Store CLI, used by the `mas` entries below

###############################################################################
# Languages & runtimes
###############################################################################

brew "go"
brew "node"
brew "nvm"
brew "pnpm"
brew "bun"
brew "python@3.13"
brew "uv"         # Python package/env manager
brew "cocoapods"

###############################################################################
# Cloud & infrastructure
###############################################################################

cask "gcloud-cli" # replaces the old `google-cloud-sdk` cask
brew "azure-cli"
brew "azcopy"
brew "doctl"      # DigitalOcean
brew "cloud-sql-proxy"
brew "tailscale"
brew "helmfile"   # pulls in helm
brew "kubectx"
brew "ko"         # build/deploy Go on Kubernetes
brew "temporal"
brew "airbytehq/tap/abctl"
brew "cloudquery/tap/cloudquery"

###############################################################################
# Databases
###############################################################################

brew "mariadb"
brew "mysql-client@8.4", link: true
brew "supabase/tap/supabase"

###############################################################################
# Dev tools
###############################################################################

brew "protobuf"
brew "protoc-gen-go"
brew "bufbuild/buf/buf"
brew "goreleaser"
brew "hugo"
brew "docker"     # CLI only; OrbStack provides the engine
cask "orbstack"   # Docker Desktop replacement
cask "postman"
cask "ngrok"
cask "wireshark-app"
cask "visual-studio-code"

###############################################################################
# Terminals
#
# You currently have all three installed. Pick one for a fresh machine and
# comment out the rest.
###############################################################################

cask "ghostty"
cask "iterm2"
cask "warp"

###############################################################################
# Applications
###############################################################################

cask "1password"
cask "1password-cli"      # required for SSH agent + commit signing
cask "raycast"
cask "bartender"
cask "google-chrome"
cask "firefox"
cask "slack"
cask "linear"             # replaces the old `linear-linear` cask
cask "notion"
cask "notion-calendar"
cask "loom"
cask "spotify"
cask "keybase"
cask "gpg-suite"
cask "microsoft-remote-desktop"
cask "adobe-creative-cloud"   # prompts for sudo; keep near the end

###############################################################################
# Fonts
###############################################################################

cask "font-fira-code"
cask "font-source-code-pro"
cask "font-source-code-pro-for-powerline"

###############################################################################
# Mac App Store
#
# Requires being signed in to the App Store first, or these fail.
###############################################################################

# mas "Magnet", id: 441258766 Raycast has a better window manager, so this is no longer needed.
mas "Feedly", id: 865500966

###############################################################################
# Go tools
###############################################################################

go "golang.org/x/tools/gopls"
go "honnef.co/go/tools/cmd/staticcheck"
go "github.com/air-verse/air"
go "github.com/spf13/cobra-cli"
go "github.com/pressly/goose/v3/cmd/goose"
go "github.com/sqlc-dev/sqlc/cmd/sqlc"
go "github.com/jschaf/pggen/cmd/pggen"
go "github.com/wailsapp/wails/v2/cmd/wails"
go "github.com/bufbuild/buf/cmd/buf"

# protoc plugins
go "google.golang.org/protobuf/cmd/protoc-gen-go"
go "google.golang.org/grpc/cmd/protoc-gen-go-grpc"
go "github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-grpc-gateway"
go "github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-openapiv2"
go "github.com/cludden/protoc-gen-go-temporal/cmd/protoc-gen-go_temporal"


###############################################################################
# VS Code extensions
###############################################################################

# Editing & keybindings
vscode "vscodevim.vim"
vscode "llam4u.nerdtree"
vscode "anthropic.claude-code"

# Themes & icons
vscode "github.github-vscode-theme"
vscode "monokai.theme-monokai-pro-vscode"
vscode "pkief.material-icon-theme"

# Git & GitHub
vscode "eamodio.gitlens"
vscode "donjayamanne.git-extension-pack"
vscode "donjayamanne.githistory"
vscode "waderyan.gitblame"
vscode "github.vscode-pull-request-github"
vscode "github.vscode-github-actions"
vscode "github.codespaces"
vscode "ziyasal.vscode-open-in-github"
vscode "codezombiech.gitignore"

# Go
vscode "golang.go"
vscode "a-h.templ"
vscode "maracko.json-to-go"

# Protobuf
vscode "bufbuild.vscode-buf"
vscode "drblury.protobuf-vsc"

# Python
vscode "ms-python.python"
vscode "ms-python.vscode-pylance"
vscode "ms-python.debugpy"
vscode "ms-python.vscode-python-envs"

# Web & JS
vscode "ms-vscode.live-server"

# Dart / Flutter
vscode "dart-code.dart-code"
vscode "dart-code.flutter"

# Containers & remote
vscode "ms-azuretools.vscode-docker"
vscode "ms-azuretools.vscode-containers"
vscode "ms-vscode-remote.remote-containers"
vscode "ms-vscode-remote.remote-ssh"
vscode "ms-vscode-remote.remote-ssh-edit"
vscode "ms-vscode.remote-explorer"
vscode "ms-vsliveshare.vsliveshare"

# Data & databases
vscode "bajdzis.vscode-database"
vscode "adpyke.vscode-sql-formatter"
vscode "ms-mssql.mssql"
vscode "ms-mssql.data-workspace-vscode"
vscode "ms-mssql.sql-bindings-vscode"
vscode "ms-mssql.sql-database-projects-vscode"
vscode "janisdd.vscode-edit-csv"
vscode "dvirtz.parquet-viewer"

# Data formats
vscode "mikestead.dotenv"


###############################################################################
# Removed / under review
#
# Left here so the reasoning isn't lost. Uncomment if you actually want them.
###############################################################################

# brew "mackup"    # archived upstream; no longer used by this repo
# brew "emacs"     # installed accidentally by `brew install cask` in the old setup
# brew "cask"      # ^ the Emacs package manager, not Homebrew Cask
# brew "mysql"     # full server; mariadb + mysql-client@8.4 cover this
# cask "authy"     # Authy desktop was discontinued in 2024; use 1Password TOTP
