#!/usr/bin/env bash
#
# macOS system defaults.
#
# A deliberately small, curated set — the settings that still work on current
# macOS and that you'd actually notice. This replaces the 800-line
# mathiasbynens/dotfiles script, most of which is now a no-op.
#
# Nothing here needs sudo unless you set COMPUTER_NAME.
#
#   COMPUTER_NAME="CB-MBP" ./install.sh macos

# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

header "macOS defaults"

# Don't let an open System Settings window write these back.
osascript -e 'tell application "System Settings" to quit' >/dev/null 2>&1 || true

###############################################################################
# Keyboard & input
###############################################################################

# Fast key repeat. KeyRepeat=1 and InitialKeyRepeat=10 are below what the
# Settings UI lets you pick, and make a real difference in vim.
defaults write NSGlobalDomain KeyRepeat -int 1
defaults write NSGlobalDomain InitialKeyRepeat -int 10

# Hold a key to repeat it instead of showing the accent picker.
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# Turn off the text substitutions that mangle code.
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false

# Full keyboard access: tab through every control in a dialog.
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

ok "keyboard & text input"

###############################################################################
# Trackpad
###############################################################################

defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

ok "tap to click"

###############################################################################
# Finder
###############################################################################

defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true

# Keep folders on top when sorting by name.
defaults write com.apple.finder _FXSortFoldersFirst -bool true

# Search the current folder by default, not the whole Mac.
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# List view in all windows.
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

# No warning when changing a file extension.
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Don't litter network volumes and USB drives with .DS_Store files.
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# ~/Library is hidden by default.
chflags nohidden "$HOME/Library" 2>/dev/null || true

ok "Finder"

###############################################################################
# Dock
###############################################################################

defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.4
defaults write com.apple.dock tilesize -int 42

# Don't clutter the Dock with recently used apps.
defaults write com.apple.dock show-recents -bool false

# No bouncing icons demanding attention.
defaults write com.apple.dock no-bouncing -bool true

ok "Dock"

###############################################################################
# Screenshots
###############################################################################

screenshot_dir="$HOME/Screenshots"
mkdir -p "$screenshot_dir"
defaults write com.apple.screencapture location -string "$screenshot_dir"
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool true

ok "screenshots -> ~/Screenshots"

###############################################################################
# Dialogs & saving
###############################################################################

# Expand the save and print panels by default.
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Save to disk by default rather than iCloud.
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# Skip the "are you sure you want to open this?" prompt for downloaded apps.
defaults write com.apple.LaunchServices LSQuarantine -bool false

ok "dialogs & saving"

###############################################################################
# Security
###############################################################################

# Require the password immediately after sleep or screen saver.
defaults write com.apple.screensaver askForPassword -int 1
defaults write com.apple.screensaver askForPasswordDelay -int 0

ok "require password on wake"

###############################################################################
# Computer name (optional, needs sudo)
###############################################################################

if [[ -n "${COMPUTER_NAME:-}" ]]; then
  sudo scutil --set ComputerName "$COMPUTER_NAME"
  sudo scutil --set HostName "$COMPUTER_NAME"
  sudo scutil --set LocalHostName "$COMPUTER_NAME"
  sudo defaults write /Library/Preferences/SystemConfiguration/com.apple.smb.server \
    NetBIOSName -string "$COMPUTER_NAME"
  ok "computer name set to $COMPUTER_NAME"
else
  skip "computer name unchanged (set COMPUTER_NAME to change it)"
fi

###############################################################################
# Apply
###############################################################################

for app in Finder Dock SystemUIServer; do
  killall "$app" >/dev/null 2>&1 || true
done

ok "restarted Finder and Dock"
info "some settings need a logout or restart to fully apply"
