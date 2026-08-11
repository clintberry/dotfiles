#!/usr/bin/env bash
#
# macOS system defaults, ported from Mathias Bynens' ~/.macos
# (https://mths.be/macos) and checked against macOS 26 on Apple Silicon.
#
# Settings that no longer do anything on current macOS were dropped rather than
# carried forward; the "Dropped upstream settings" section at the bottom records
# each one and why, so nobody has to re-derive it.
#
# User-level settings always run and need no password. System-level settings
# (energy, time zone, software update) need sudo — the script asks once, and
# skips that section cleanly if you decline.
#
#   ./install.sh macos
#   COMPUTER_NAME="CB-MBP" ./install.sh macos   # also set the machine name

# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

header "macOS defaults"

# Don't let an open System Settings window write these back.
osascript -e 'tell application "System Settings" to quit' >/dev/null 2>&1 || true

###############################################################################
# General UI/UX
###############################################################################

# Sidebar icon size: 1 small, 2 medium, 3 large.
defaults write NSGlobalDomain NSTableViewDefaultSizeMode -int 2

# Always show scrollbars. Also: WhenScrolling, Automatic.
defaults write NSGlobalDomain AppleShowScrollBars -string "Always"

defaults write NSGlobalDomain NSUseAnimatedFocusRing -bool false

# Faster window resizing in Cocoa apps.
defaults write NSGlobalDomain NSWindowResizeTime -float 0.001

# Expand the save and print panels by default.
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Save to disk by default rather than iCloud.
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# Quit the printer app once the queue drains.
defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool true

# Skip the "are you sure you want to open this?" prompt for downloaded apps.
defaults write com.apple.LaunchServices LSQuarantine -bool false

# Show ASCII control characters as caret notation in standard text views.
defaults write NSGlobalDomain NSTextShowsControlCharacters -bool true

# Help Viewer in a normal window instead of always-on-top.
defaults write com.apple.helpviewer DevMode -bool true

ok "general UI"

###############################################################################
# Keyboard & input
###############################################################################

# Fast key repeat. Both are below what the Settings UI lets you pick, and make
# a real difference in vim.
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

# US formats and units.
defaults write NSGlobalDomain AppleLanguages -array "en"
defaults write NSGlobalDomain AppleLocale -string "en_US@currency=USD"
defaults write NSGlobalDomain AppleMeasurementUnits -string "Inches"
defaults write NSGlobalDomain AppleMetricUnits -bool false

# Stop Music from hijacking the keyboard media keys.
launchctl unload -w /System/Library/LaunchAgents/com.apple.rcd.plist 2>/dev/null || true

ok "keyboard & text input"

###############################################################################
# Trackpad
###############################################################################

defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

# Bottom-right corner as right-click.
# defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadCornerSecondaryClick -int 2
# defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadRightClick -bool true

# Reverse "natural" scrolling.
# defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false

ok "tap to click"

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
# Finder
###############################################################################

defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true

# No window or Get Info animations.
defaults write com.apple.finder DisableAllAnimations -bool true

# Keep folders on top when sorting by name.
defaults write com.apple.finder _FXSortFoldersFirst -bool true

# Search the current folder by default, not the whole Mac.
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# List view everywhere. Others: icnv, clmv, glyv.
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

# No warning when changing a file extension, or emptying the Trash.
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder WarnOnEmptyTrash -bool false

# Expand General, Open With, and Sharing & Permissions in Get Info.
defaults write com.apple.finder FXInfoPanesExpanded -dict \
  General -bool true \
  OpenWith -bool true \
  Privileges -bool true

# Don't litter network volumes and USB drives with .DS_Store files.
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Skip disk image verification.
defaults write com.apple.frameworks.diskimages skip-verify -bool true
defaults write com.apple.frameworks.diskimages skip-verify-locked -bool true
defaults write com.apple.frameworks.diskimages skip-verify-remote -bool true

# Open a Finder window when a volume is mounted.
defaults write com.apple.frameworks.diskimages auto-open-ro-root -bool true
defaults write com.apple.frameworks.diskimages auto-open-rw-root -bool true
defaults write com.apple.finder OpenWindowForNewRemovableDisk -bool true

# AirDrop over Ethernet.
defaults write com.apple.NetworkBrowser BrowseAllInterfaces -bool true

# Full POSIX path in the window title.
# defaults write com.apple.finder _FXShowPosixPathInTitle -bool true

# Show these on the desktop.
# defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
# defaults write com.apple.finder ShowHardDrivesOnDesktop -bool true
# defaults write com.apple.finder ShowMountedServersOnDesktop -bool true
# defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true

# ~/Library is hidden by default. The xattr only exists on some installs.
chflags nohidden "$HOME/Library" 2>/dev/null || true
xattr -d com.apple.FinderInfo "$HOME/Library" 2>/dev/null || true

# Icon view: snap to grid, wider spacing, bigger icons. Upstream used plain
# `Set`, which fails on a fresh Mac where the key path doesn't exist yet, so
# fall back to `Add`. Desktop, network/removable, and local windows each keep
# their own copy of these settings.
plist="$HOME/Library/Preferences/com.apple.finder.plist"
for view in DesktopViewSettings FK_StandardViewSettings StandardViewSettings; do
  for kv in "arrangeBy string grid" "gridSpacing real 100" "iconSize real 80"; do
    read -r key type value <<<"$kv"
    path=":$view:IconViewSettings:$key"
    /usr/libexec/PlistBuddy -c "Set $path $value" "$plist" >/dev/null 2>&1 ||
      /usr/libexec/PlistBuddy -c "Add $path $type $value" "$plist" >/dev/null 2>&1 ||
      true
  done
done

ok "Finder"

###############################################################################
# Dock & hot corners
###############################################################################

defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.4
defaults write com.apple.dock tilesize -int 42

# Scale rather than genie, and minimize into the app icon.
defaults write com.apple.dock mineffect -string "scale"
defaults write com.apple.dock minimize-to-application -bool true

# Highlight hover in stack grid view.
defaults write com.apple.dock mouse-over-hilite-stack -bool true

# Translucent icons for hidden apps.
defaults write com.apple.dock showhidden -bool true

# Don't animate apps launching from the Dock.
defaults write com.apple.dock launchanim -bool false

# Don't reorder Spaces by most recent use.
defaults write com.apple.dock mru-spaces -bool false

# Don't clutter the Dock with recently used apps, and don't bounce.
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock no-bouncing -bool true

# Wipe the default app icons and show only running apps. This is what you want
# on a new Mac and probably not what you want on an existing one — comment both
# out if you've curated your Dock.
defaults write com.apple.dock persistent-apps -array
defaults write com.apple.dock static-only -bool true

# Hot corners. 0 no-op, 2 Mission Control, 3 app windows, 4 Desktop,
# 5 start screen saver, 6 disable screen saver, 10 sleep display,
# 11 Launchpad, 12 Notification Center, 13 Lock Screen.
defaults write com.apple.dock wvous-bl-corner -int 13
defaults write com.apple.dock wvous-bl-modifier -int 0

ok "Dock & hot corners"

###############################################################################
# Dialogs & saving
###############################################################################

# Require the password immediately after sleep or screen saver. Ventura moved
# this to System Settings → Lock Screen and these keys may now be inert; kept
# because they still do the right thing where they are honored, but verify in
# Lock Screen settings rather than trusting this.
defaults write com.apple.screensaver askForPassword -int 1
defaults write com.apple.screensaver askForPasswordDelay -int 0

ok "lock screen"

###############################################################################
# Terminal & iTerm
###############################################################################

# UTF-8 only in Terminal.app.
defaults write com.apple.terminal StringEncodings -array 4

defaults write com.googlecode.iterm2 PromptOnQuit -bool false

ok "terminals"

###############################################################################
# Activity Monitor
###############################################################################

defaults write com.apple.ActivityMonitor OpenMainWindow -bool true
defaults write com.apple.ActivityMonitor IconType -int 5
defaults write com.apple.ActivityMonitor ShowCategory -int 0
defaults write com.apple.ActivityMonitor SortColumn -string "CPUUsage"
defaults write com.apple.ActivityMonitor SortDirection -int 0

ok "Activity Monitor"

###############################################################################
# Time Machine, Photos, App Store
###############################################################################

# Don't offer every new disk as a backup volume.
defaults write com.apple.TimeMachine DoNotOfferNewDisksForBackup -bool true

# Don't launch Photos when a device is plugged in.
defaults -currentHost write com.apple.ImageCapture disableHotPlug -bool true

defaults write com.apple.appstore WebKitDeveloperExtras -bool true
defaults write com.apple.commerce AutoUpdate -bool true

ok "Time Machine, Photos, App Store"

###############################################################################
# Google Chrome
###############################################################################

# Backswipe on trackpad and Magic Mouse is far too easy to trigger.
defaults write com.google.Chrome AppleEnableSwipeNavigateWithScrolls -bool false
defaults write com.google.Chrome AppleEnableMouseSwipeNavigateWithScrolls -bool false

# Native print dialog, expanded.
defaults write com.google.Chrome DisablePrintPreview -bool true
defaults write com.google.Chrome PMPrintingExpandedStateForPrint2 -bool true

ok "Chrome"

###############################################################################
# Safari
#
# Safari's preferences moved inside its sandbox, so these only apply if the
# terminal running this has Full Disk Access. Without it the writes fail
# silently, which is worse than not trying — so check first and say so.
###############################################################################

safari_plist="$HOME/Library/Containers/com.apple.Safari/Data/Library/Preferences/com.apple.Safari.plist"
if [[ -r "$safari_plist" ]]; then
  defaults write com.apple.Safari UniversalSearchEnabled -bool false
  defaults write com.apple.Safari SuppressSearchSuggestions -bool true
  defaults write com.apple.Safari ShowFullURLInSmartSearchField -bool true
  defaults write com.apple.Safari WarnAboutFraudulentWebsites -bool true
  defaults write com.apple.Safari InstallExtensionUpdatesAutomatically -bool true

  # Develop menu and Web Inspector.
  defaults write com.apple.Safari IncludeDevelopMenu -bool true
  defaults write com.apple.Safari WebKitDeveloperExtrasEnabledPreferenceKey -bool true
  defaults write com.apple.Safari \
    com.apple.Safari.ContentPageGroupIdentifier.WebKit2DeveloperExtrasEnabled -bool true
  ok "Safari"
else
  skip "Safari settings need Full Disk Access for this terminal — skipped"
fi

###############################################################################
# System-level settings (needs sudo)
###############################################################################

header "System settings"

if sudo -v 2>/dev/null; then
  # Keep the sudo timestamp alive for the rest of this section.
  while true; do
    sudo -n true
    sleep 60
    kill -0 "$$" 2>/dev/null || exit
  done 2>/dev/null &
  sudo_keepalive=$!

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

  # Mute the startup chime. The old SystemAudioVolume key was Intel-era;
  # StartupMute is what Apple Silicon reads.
  sudo nvram StartupMute=%01 2>/dev/null || warn "couldn't set StartupMute"

  # Show IP, hostname, and OS version when you click the clock on the login screen.
  sudo defaults write /Library/Preferences/com.apple.loginwindow AdminHostInfo HostName

  sudo systemsetup -settimezone "America/Denver" >/dev/null 2>&1 || true

  # Energy. standbydelay and hibernatemode are Intel-only and are left out.
  sudo pmset -a lidwake 1
  sudo pmset -a autorestart 1
  sudo pmset -a displaysleep 15
  sudo pmset -c sleep 0          # never sleep on AC
  sudo pmset -b sleep 5          # sleep after 5 minutes on battery
  sudo systemsetup -setrestartfreeze on >/dev/null 2>&1 || true

  # Software update. These live in the system domain — writing them to the user
  # domain, as the upstream script did, has no effect.
  sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticCheckEnabled -bool true
  sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate ScheduleFrequency -int 1
  sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticDownload -int 1
  sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate CriticalUpdateInstall -int 1

  kill "$sudo_keepalive" 2>/dev/null || true
  ok "energy, time zone, login window, software update"
else
  warn "no sudo — skipped energy, time zone, login window, and software update"
  warn "re-run ./install.sh macos to apply them"
fi

###############################################################################
# Caps Lock -> Escape
#
# hidutil mappings are wiped on every boot, so the real setting lives in a
# LaunchAgent that reapplies it at login. home/Library/LaunchAgents holds it and
# the symlinks step links it into place; this only loads it, so the remap takes
# effect now instead of after a logout.
###############################################################################

caps_label="com.clintberry.capslock-to-escape"
caps_agent="$HOME/Library/LaunchAgents/$caps_label.plist"

if [[ -f "$caps_agent" ]]; then
  launchctl bootout "gui/$UID/$caps_label" 2>/dev/null || true
  if launchctl bootstrap "gui/$UID" "$caps_agent" 2>/dev/null; then
    ok "Caps Lock remapped to Escape"
  else
    warn "couldn't load $caps_label — it will apply at next login"
  fi
else
  skip "Caps Lock agent not linked yet — run ./install.sh symlinks first"
fi

###############################################################################
# Apply
###############################################################################

# cfprefsd caches preferences, so kill it first or the plist edits above can be
# written back from cache.
for app in cfprefsd Dock Finder SystemUIServer "Activity Monitor" "Google Chrome"; do
  killall "$app" >/dev/null 2>&1 || true
done

ok "restarted Finder, Dock, and friends"
info "some settings need a logout or restart to fully apply"

###############################################################################
# Dropped upstream settings
#
# Carried in the original script but verified dead on macOS 26. Recorded so the
# next person doesn't spend an evening working out why they do nothing.
#
#   com.apple.dashboard mcx-disabled     Dashboard was removed in Catalina.
#   com.apple.dock dashboard-in-overlay  Same.
#   Launchpad reset (Dock/*.db)          macOS 26 replaced Launchpad; no db exists.
#   pmset -a standbydelay 86400          Not settable on Apple Silicon.
#   pmset -a hibernatemode 0             Same.
#   CGFontRenderingFontSmoothingDisabled Subpixel antialiasing died with Mojave.
#   AppleFontSmoothing                   Same.
#   BluetoothAudioAgent bitpool keys     SBC bitpool tuning is ignored; macOS
#                                        negotiates AAC now.
#   lsregister -kill -r                  Slow, and rebuilds a database macOS
#                                        maintains on its own.
#   com.apple.systempreferences keys     System Preferences became System
#                                        Settings in Ventura; the domain is gone.
#
# Left out on purpose rather than because they're broken: the Spotlight
# indexing block (Raycast handles launching), the Terminal Solarized theme
# AppleScript, and app settings for software not installed here (Transmission,
# Tweetbot, Twitter, Opera, SizeUp, Spectacle).
###############################################################################
