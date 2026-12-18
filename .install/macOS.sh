#!/bin/bash
# TODO: incorporate things from https://git.herrbischoff.com/awesome-macos-command-line/about/
# Close System Settings, to prevent it from overriding settings we’re about to change
osascript -e 'tell application "System Settings" to quit'

###############################################################################
# General UI/UX                                                               #
###############################################################################
section "Setting up UI/UX"

# Link iCloud Drive from home dir for ease of use
ln -s "${HOME}/Library/Mobile Documents/com~apple~CloudDocs" "${HOME}/iCloud Drive"

# Add custom tones to the system sounds
[ -d ~/.aiff_tones/ ] && mkdir -p ~/Library/Sounds && ln -s ~/.aiff_tones/ ~/Library/Sounds/Custom\ Tones

# Disable guest access
# A fresh Mac has no Guest account
if dscl . -read /Users/Guest > /dev/null 2>&1; then
  sudo /usr/bin/dscl . -delete /Users/Guest
  sudo /usr/bin/security delete-generic-password -a Guest -s com.apple.loginwindow.guest-account -D "application password" /Library/Keychains/System.keychain
fi
sudo defaults write /Library/Preferences/com.apple.loginwindow GuestEnabled -bool FALSE

# Turn on the firewall
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on

# Use Touch ID for sudo. sudo_local survives macOS updates, unlike /etc/pam.d/sudo
sed 's/^#auth/auth/' /etc/pam.d/sudo_local.template | sudo tee /etc/pam.d/sudo_local > /dev/null

# Show Time Machine in the menu bar. Wi-Fi and Battery show by default, and Control
# Center (not this list) manages Bluetooth and Siri.
defaults write com.apple.systemuiserver menuExtras -array-add \
  "/System/Library/CoreServices/Menu Extras/TimeMachine.menu"

# Set computer name (as done via System Preferences → Sharing)
NAME=$(ask "What should this Mac be named?" "WorkPete")
section "Setting up Computer/Network name"
MACHINE_NAME=${NAME// /-}
sudo scutil --set ComputerName $NAME
sudo scutil --set HostName $NAME
sudo scutil --set LocalHostName $MACHINE_NAME
sudo defaults write /Library/Preferences/SystemConfiguration/com.apple.smb.server NetBIOSName -string $MACHINE_NAME

# Set standby delay to 24 hours (default is 1 hour)
# sudo pmset -a standbydelay 86400

# Disable the sound effects on boot
# sudo nvram SystemAudioVolume=" "

# Disable transparency in the menu bar and elsewhere on Yosemite
# defaults write com.apple.universalaccess reduceTransparency -bool true

# Set highlight color to green
# defaults write NSGlobalDomain AppleHighlightColor -string "0.764700 0.976500 0.568600"

# Disable the over-the-top focus ring animation
defaults write NSGlobalDomain NSUseAnimatedFocusRing -bool false

# Set sidebar icon size to medium
# defaults write NSGlobalDomain NSTableViewDefaultSizeMode -int 2

# Always show scrollbars
# defaults write NSGlobalDomain AppleShowScrollBars -string "Always"
# Possible values: `WhenScrolling`, `Automatic` and `Always`

# Disable smooth scrolling
# (Uncomment if you’re on an older Mac that messes up the animation)
#defaults write NSGlobalDomain NSScrollAnimationEnabled -bool false

# Disable opening and closing window animations
defaults write NSGlobalDomain NSAutomaticWindowAnimationsEnabled -bool false

# Increase window resize speed for Cocoa applications
defaults write NSGlobalDomain NSWindowResizeTime -float 0.001

# Show the document proxy icon in window titles without hovering first
defaults write NSGlobalDomain NSToolbarTitleViewRolloverDelay -float 0

# Expand save panel by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

# Expand print panel by default
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Save to disk (not to iCloud) by default
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# Automatically quit printer app once the print jobs complete
defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool true

# Disable the “Are you sure you want to open this application?” dialog
defaults write com.apple.LaunchServices LSQuarantine -bool false

# Remove duplicates in the “Open With” menu (also see `lscleanup` alias)
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -r -domain local -domain system -domain user

# Display ASCII control characters using caret notation in standard text views
# Try e.g. `cd /tmp; unidecode "\x{0000}" > cc.txt; open -e cc.txt`
defaults write NSGlobalDomain NSTextShowsControlCharacters -bool true

# Disable Resume system-wide
# defaults write com.apple.systempreferences NSQuitAlwaysKeepsWindows -bool false

# Disable automatic termination of inactive apps
defaults write NSGlobalDomain NSDisableAutomaticTermination -bool true

# Disable the crash reporter
# defaults write com.apple.CrashReporter DialogType -string "none"

# Fix for the ancient UTF-8 bug in QuickLook (https://mths.be/bbo)
# Commented out, as this is known to cause problems in various Adobe apps :(
# See https://github.com/mathiasbynens/dotfiles/issues/237
#echo "0x08000100:0" > ~/.CFUserTextEncoding

# Reveal IP address, hostname, OS version, etc. when clicking the clock
# in the login window
sudo defaults write /Library/Preferences/com.apple.loginwindow AdminHostInfo HostName

# Restart automatically if the computer freezes
sudo systemsetup -setrestartfreeze on 2> /dev/null # it logs an InternetServices error, but works

# Never go into computer sleep mode
# sudo systemsetup -setcomputersleep Off > /dev/null

# Disable automatic capitalization as it’s annoying when typing code
# defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false

# Disable smart dashes as they’re annoying when typing code
# defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

# Disable automatic period substitution as it’s annoying when typing code
# defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false

# Disable smart quotes as they’re annoying when typing code
# defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false

# Disable auto-correct
# defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false

###############################################################################
# Trackpad, mouse, keyboard, Bluetooth accessories, and input                 #
###############################################################################
section "Setting up Trackpad, mouse, keyboard, Bluetooth accessories, and input"

# Trackpad: enable tap to click for this user and for the login screen
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

# Trackpad: map bottom right corner to right-click
# defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadCornerSecondaryClick -int 2
# defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadRightClick -bool true
# defaults -currentHost write NSGlobalDomain com.apple.trackpad.trackpadCornerClickBehavior -int 1
# defaults -currentHost write NSGlobalDomain com.apple.trackpad.enableSecondaryClick -bool true

# Disable “natural” (Lion-style) scrolling
# defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false

# Enable full keyboard access for all controls
# (e.g. enable Tab in modal dialogs)
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

# Use scroll gesture with the Ctrl (^) modifier key to zoom
# defaults write com.apple.universalaccess closeViewScrollWheelToggle -bool true
# defaults write com.apple.universalaccess HIDScrollZoomModifierMask -int 262144

# Follow the keyboard focus while zoomed in
defaults write com.apple.universalaccess closeViewZoomFollowsFocus -bool true

# Disable press-and-hold for keys in favor of key repeat
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# Set a blazingly fast keyboard repeat rate
defaults write NSGlobalDomain KeyRepeat -int 1
defaults write NSGlobalDomain InitialKeyRepeat -int 15

# Set language and text formats
defaults write NSGlobalDomain AppleLanguages -array "en" "pt"
defaults write NSGlobalDomain AppleLocale -string "en_US@currency=USD"
defaults write NSGlobalDomain AppleMeasurementUnits -string "Inches"
defaults write NSGlobalDomain AppleMetricUnits -bool false

# Set the timezone; see `sudo systemsetup -listtimezones` for other values
sudo systemsetup -settimezone "America/Denver" > /dev/null 2>&1

###############################################################################
# Screen                                                                      #
###############################################################################
section "Setting up Screen"

# Require password immediately after sleep or screen saver begins
defaults write com.apple.screensaver askForPassword -int 1
defaults write com.apple.screensaver askForPasswordDelay -int 0

# Save screenshots to the desktop
# defaults write com.apple.screencapture location -string "${HOME}/Desktop"

# Save screenshots in PNG format (other options: BMP, GIF, JPG, PDF, TIFF)
defaults write com.apple.screencapture type -string "png"

# Disable shadow in screenshots
# defaults write com.apple.screencapture disable-shadow -bool true

###############################################################################
# Finder                                                                      #
###############################################################################
section "Setting up Finder"

# Finder: allow quitting via ⌘ + Q; doing so will also hide desktop icons
defaults write com.apple.finder QuitMenuItem -bool true

# Finder: disable window animations and Get Info animations
# defaults write com.apple.finder DisableAllAnimations -bool true

# Set Downloads as the default location for new Finder windows
# For Desktop, use `PfDe` and `file://${HOME}/Desktop/`
# For other paths, use `PfLo` and `file:///full/path/here/`
defaults write com.apple.finder NewWindowTarget -string "PfLo"
defaults write com.apple.finder NewWindowTargetPath -string "file://${HOME}/Downloads/"

# Show icons for hard drives, servers, and removable media on the desktop
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowMountedServersOnDesktop -bool true
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true

# Finder: show hidden files by default
defaults write com.apple.finder AppleShowAllFiles -bool true

# Finder: show all filename extensions
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

# Finder: show status bar
defaults write com.apple.finder ShowStatusBar -bool true

# Finder: show path bar
defaults write com.apple.finder ShowPathbar -bool true

# Display full POSIX path as Finder window title
# defaults write com.apple.finder _FXShowPosixPathInTitle -bool true

# Keep folders on top when sorting by name
# defaults write com.apple.finder _FXSortFoldersFirst -bool true

# When performing a search, search the current folder by default
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Disable the warning when changing a file extension
# defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Enable spring loading for directories
defaults write NSGlobalDomain com.apple.springing.enabled -bool true

# Remove the spring loading delay for directories
# defaults write NSGlobalDomain com.apple.springing.delay -float 0

# Avoid creating .DS_Store files on network or USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Disable disk image verification
defaults write com.apple.frameworks.diskimages skip-verify -bool true
defaults write com.apple.frameworks.diskimages skip-verify-locked -bool true
defaults write com.apple.frameworks.diskimages skip-verify-remote -bool true

# Automatically open a new Finder window when a volume is mounted
defaults write com.apple.frameworks.diskimages auto-open-ro-root -bool true
defaults write com.apple.frameworks.diskimages auto-open-rw-root -bool true
defaults write com.apple.finder OpenWindowForNewRemovableDisk -bool true

# Show item info near icons on the desktop and in other icon views
# /usr/libexec/PlistBuddy -c "Set :DesktopViewSettings:IconViewSettings:showItemInfo true" ~/Library/Preferences/com.apple.finder.plist
# /usr/libexec/PlistBuddy -c "Set :FK_StandardViewSettings:IconViewSettings:showItemInfo true" ~/Library/Preferences/com.apple.finder.plist
# /usr/libexec/PlistBuddy -c "Set :StandardViewSettings:IconViewSettings:showItemInfo true" ~/Library/Preferences/com.apple.finder.plist

# Show item info to the right of the icons on the desktop
# /usr/libexec/PlistBuddy -c "Set DesktopViewSettings:IconViewSettings:labelOnBottom false" ~/Library/Preferences/com.apple.finder.plist

# Enable snap-to-grid for icons on the desktop and in other icon views
/usr/libexec/PlistBuddy -c "Set :DesktopViewSettings:IconViewSettings:arrangeBy grid" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Set :FK_StandardViewSettings:IconViewSettings:arrangeBy grid" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Set :StandardViewSettings:IconViewSettings:arrangeBy grid" ~/Library/Preferences/com.apple.finder.plist

# Increase grid spacing for icons on the desktop and in other icon views
/usr/libexec/PlistBuddy -c "Set :DesktopViewSettings:IconViewSettings:gridSpacing 100" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Set :FK_StandardViewSettings:IconViewSettings:gridSpacing 100" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Set :StandardViewSettings:IconViewSettings:gridSpacing 100" ~/Library/Preferences/com.apple.finder.plist

# Increase the size of icons on the desktop and in other icon views
/usr/libexec/PlistBuddy -c "Set :DesktopViewSettings:IconViewSettings:iconSize 80" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Set :FK_StandardViewSettings:IconViewSettings:iconSize 80" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Set :StandardViewSettings:IconViewSettings:iconSize 80" ~/Library/Preferences/com.apple.finder.plist

# Use list view in all Finder windows by default
# Four-letter codes for the other view modes: `icnv`, `clmv`, `Flwv`
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

# Disable the warning before emptying the Trash
# defaults write com.apple.finder WarnOnEmptyTrash -bool false

# Show the ~/Library folder
# A fresh Mac has no FinderInfo attribute to remove
chflags nohidden ~/Library && xattr -d com.apple.FinderInfo ~/Library 2> /dev/null || true

# Expand the following File Info panes:
# “General”, “Open with”, and “Sharing & Permissions”
defaults write com.apple.finder FXInfoPanesExpanded -dict \
  General -bool true \
  OpenWith -bool true \
  Privileges -bool true

###############################################################################
# Dock                                                                        #
###############################################################################
# The OnShape web app has to exist before it can go in the Dock
open -a Safari https://cad.onshape.com
manual_step "Sign in to OnShape in Safari, then choose **File > Add to Dock** and name the app **OnShape**."

section "Setting up Dock"

# Enable highlight hover effect for the grid view of a stack (Dock)
defaults write com.apple.dock mouse-over-hilite-stack -bool true

# Set the icon size of Dock items to 36 pixels
# defaults write com.apple.dock tilesize -int 36

# Change minimize/maximize window effect
# defaults write com.apple.dock mineffect -string "scale"

# Minimize windows into their application’s icon
defaults write com.apple.dock minimize-to-application -bool true

# Enable spring loading for all Dock items
defaults write com.apple.dock enable-spring-load-actions-on-all-items -bool true

# Show indicator lights for open applications in the Dock
defaults write com.apple.dock show-process-indicators -bool true

# Wipe all (default) app icons from the Dock
# This is only really useful when setting up a new Mac, or if you don’t use
# the Dock to launch apps.
# defaults write com.apple.dock persistent-apps -array

# Show only open applications in the Dock
# defaults write com.apple.dock static-only -bool true

# Don’t animate opening applications from the Dock
# defaults write com.apple.dock launchanim -bool false

# Speed up Mission Control animations
# defaults write com.apple.dock expose-animation-duration -float 0.1

# Don’t group windows by application in Mission Control
# (i.e. use the old Exposé behavior instead)
# defaults write com.apple.dock expose-group-by-app -bool false

# Don’t automatically rearrange Spaces based on most recent use
defaults write com.apple.dock mru-spaces -bool false

# Scroll up on a Dock icon to show that app's windows
defaults write com.apple.dock scroll-to-open -bool true

# Remove the auto-hiding Dock delay
# defaults write com.apple.dock autohide-delay -float 0

# Remove the animation when hiding/showing the Dock
# defaults write com.apple.dock autohide-time-modifier -float 0

# Automatically hide and show the Dock
defaults write com.apple.dock autohide -bool true

# Make Dock icons of hidden applications translucent
defaults write com.apple.dock showhidden -bool true

# Don’t show recent applications in Dock
# defaults write com.apple.dock show-recents -bool false

# Add iOS & Watch Simulator to Apps
[ -d /Applications/Xcode.app ] && sudo ln -sf "/Applications/Xcode.app/Contents/Developer/Applications/Simulator.app" "/Applications/Simulator.app"
# sudo ln -sf "/Applications/Xcode.app/Contents/Developer/Applications/Simulator (Watch).app" "/Applications/Simulator (Watch).app"

# Set the Dock apps. Apps that aren't installed are skipped.
dockutil --remove all --no-restart > /dev/null
for APP in \
  'Mail' \
  'Calendar' \
  'Safari' \
  'Reminders' \
  'SPACER' \
  'Slack' \
  'Music' \
  'SPACER' \
  'iTerm' \
  'Claude' \
  'OnShape' \
  'SPACER'
do
  if [ "$APP" = 'SPACER' ]; then
    dockutil --add '' --type spacer --section apps --no-restart > /dev/null
    continue
  fi
  for APP_DIR in /Applications /System/Applications "${HOME}/Applications"; do
    if [ -d "$APP_DIR/$APP.app" ]; then
      dockutil --add "$APP_DIR/$APP.app" --no-restart > /dev/null
      break
    fi
  done
done
# A Dock with unsaved changes (such as a new recent app) writes its own list back over
# dockutil's when it quits, so kill it without letting it save
killall -KILL Dock

###############################################################################
# Hot Corners                                                                 #
#                                                                             #
# Possible values:                                                            #
#  0: no-op                                                                   #
#  2: Mission Control                                                         #
#  3: Show application windows                                                #
#  4: Desktop                                                                 #
#  5: Start screen saver                                                      #
#  6: Disable screen saver                                                    #
# 10: Put display to sleep                                                    #
# 11: Launchpad                                                               #
# 12: Notification Center                                                     #
# 13: Lock Screen                                                             #
# 14: Quick Note                                                              #
###############################################################################
section "Setting up Hot Corners"

# Top left screen corner → Mission Control
# defaults write com.apple.dock wvous-tl-corner -int 2
# defaults write com.apple.dock wvous-tl-modifier -int 0

# Top right screen corner → Start Screen Saver
defaults write com.apple.dock wvous-tr-corner -int 5
defaults write com.apple.dock wvous-tr-modifier -int 0

# Bottom left screen corner → Start screen saver
# defaults write com.apple.dock wvous-bl-corner -int 5
# defaults write com.apple.dock wvous-bl-modifier -int 0

###############################################################################
# Safari & WebKit                                                             #
###############################################################################
section "Setting up Safari & Webkit"

# Safari and Mail keep their settings in protected containers
# killall, because a busy Safari makes a quit request time out after 2 minutes
open -a Safari && sleep 2 && killall Safari
open -a Mail && sleep 2 && killall Mail
SAFARI="${HOME}/Library/Containers/com.apple.Safari/Data/Library/Preferences/com.apple.Safari"
MAIL="${HOME}/Library/Containers/com.apple.mail/Data/Library/Preferences/com.apple.mail"

# Privacy: don’t send search queries to Apple
# defaults write "$SAFARI" UniversalSearchEnabled -bool false
# defaults write "$SAFARI" SuppressSearchSuggestions -bool true

# Press Tab to highlight each item on a web page
defaults write "$SAFARI" WebKitTabToLinksPreferenceKey -bool true
defaults write "$SAFARI" com.apple.Safari.ContentPageGroupIdentifier.WebKit2TabsToLinks -bool true

# Show the full URL in the address bar (note: this still hides the scheme)
defaults write "$SAFARI" ShowFullURLInSmartSearchField -bool true

# Set Safari’s home page to `about:blank` for faster loading
# defaults write "$SAFARI" HomePage -string "about:blank"

# Prevent Safari from opening ‘safe’ files automatically after downloading
defaults write "$SAFARI" AutoOpenSafeDownloads -bool false

# Allow hitting the Backspace key to go to the previous page in history
defaults write "$SAFARI" com.apple.Safari.ContentPageGroupIdentifier.WebKit2BackspaceKeyNavigationEnabled -bool true

# Show Safari’s bookmarks bar by default
defaults write "$SAFARI" ShowFavoritesBar -bool true

# Hide Safari’s sidebar in Top Sites
defaults write "$SAFARI" ShowSidebarInTopSites -bool false

# Disable Safari’s thumbnail cache for History and Top Sites
# defaults write "$SAFARI" DebugSnapshotsUpdatePolicy -int 2

# Enable Safari’s debug menu
defaults write "$SAFARI" IncludeInternalDebugMenu -bool true

# Make Safari’s search banners default to Contains instead of Starts With
defaults write "$SAFARI" FindOnPageMatchesWordStartsOnly -bool false

# Remove useless icons from Safari’s bookmarks bar
# defaults write "$SAFARI" ProxiesInBookmarksBar "()"

# Enable the Develop menu and the Web Inspector in Safari
defaults write "$SAFARI" IncludeDevelopMenu -bool true
defaults write "$SAFARI" WebKitDeveloperExtrasEnabledPreferenceKey -bool true
defaults write "$SAFARI" com.apple.Safari.ContentPageGroupIdentifier.WebKit2DeveloperExtrasEnabled -bool true

# Add a context menu item for showing the Web Inspector in web views
defaults write NSGlobalDomain WebKitDeveloperExtras -bool true

# Enable continuous spellchecking
defaults write "$SAFARI" WebContinuousSpellCheckingEnabled -bool true

# Disable auto-correct
# defaults write "$SAFARI" WebAutomaticSpellingCorrectionEnabled -bool false

# Disable AutoFill
# defaults write "$SAFARI" AutoFillFromAddressBook -bool false
# defaults write "$SAFARI" AutoFillPasswords -bool false
# defaults write "$SAFARI" AutoFillCreditCardData -bool false
# defaults write "$SAFARI" AutoFillMiscellaneousForms -bool false

# Warn about fraudulent websites
defaults write "$SAFARI" WarnAboutFraudulentWebsites -bool true

# Block pop-up windows
defaults write "$SAFARI" WebKitJavaScriptCanOpenWindowsAutomatically -bool false
defaults write "$SAFARI" com.apple.Safari.ContentPageGroupIdentifier.WebKit2JavaScriptCanOpenWindowsAutomatically -bool false

# Disable auto-playing video
# defaults write "$SAFARI" WebKitMediaPlaybackAllowsInline -bool false
# defaults write "$SAFARI" com.apple.Safari.ContentPageGroupIdentifier.WebKit2AllowsInlineMediaPlayback -bool false

# Update extensions automatically
defaults write "$SAFARI" InstallExtensionUpdatesAutomatically -bool true

# Show icons in tabes
defaults write "$SAFARI" ShowIconsInTabs -bool true

# Don't auto-fill passwords
defaults write "$SAFARI" AutoFillPasswords -bool false

###############################################################################
# Music                                                                      #
###############################################################################
section "Setting up Music"

# Enable Music half stars
defaults write com.apple.music allow-half-stars -bool TRUE

###############################################################################
# Mail                                                                        #
###############################################################################
section "Setting up Mail"

# Disable send and reply animations in Mail.app
# defaults write "$MAIL" DisableReplyAnimations -bool true
# defaults write "$MAIL" DisableSendAnimations -bool true

# Copy email addresses as `foo@example.com` instead of `Foo Bar <foo@example.com>` in Mail.app
defaults write "$MAIL" AddressesIncludeNameOnPasteboard -bool false

# Add the keyboard shortcut ⌘ + Enter to send an email in Mail.app
defaults write "$MAIL" NSUserKeyEquivalents -dict-add "Send" "@\\U21a9"

# Display emails in threaded mode, sorted by date (oldest at the top)
defaults write "$MAIL" DraftsViewerAttributes -dict-add "DisplayInThreadedMode" -string "yes"
defaults write "$MAIL" DraftsViewerAttributes -dict-add "SortedDescending" -string "yes"
defaults write "$MAIL" DraftsViewerAttributes -dict-add "SortOrder" -string "received-date"

# Disable inline attachments (just show the icons)
defaults write "$MAIL" DisableInlineAttachmentViewing -bool true

# Disable automatic spell checking
# defaults write "$MAIL" SpellCheckingBehavior -string "NoSpellCheckingEnabled"

###############################################################################
# Spotlight                                                                   #
###############################################################################
section "Setting up Spotlight"

# Change indexing order and disable some search results
# Yosemite-specific search results (remove them if you are using macOS 10.9 or older):
#   MENU_DEFINITION
#   MENU_CONVERSION
#   MENU_EXPRESSION
#   MENU_SPOTLIGHT_SUGGESTIONS (send search queries to Apple)
#   MENU_WEBSEARCH             (send search queries to Apple)
#   MENU_OTHER
defaults write com.apple.spotlight orderedItems -array \
  '{"enabled" = 1;"name" = "APPLICATIONS";}' \
  '{"enabled" = 1;"name" = "SYSTEM_PREFS";}' \
  '{"enabled" = 1;"name" = "DIRECTORIES";}' \
  '{"enabled" = 1;"name" = "PDF";}' \
  '{"enabled" = 1;"name" = "FONTS";}' \
  '{"enabled" = 0;"name" = "DOCUMENTS";}' \
  '{"enabled" = 0;"name" = "MESSAGES";}' \
  '{"enabled" = 0;"name" = "CONTACT";}' \
  '{"enabled" = 0;"name" = "EVENT_TODO";}' \
  '{"enabled" = 0;"name" = "IMAGES";}' \
  '{"enabled" = 0;"name" = "BOOKMARKS";}' \
  '{"enabled" = 0;"name" = "MUSIC";}' \
  '{"enabled" = 0;"name" = "MOVIES";}' \
  '{"enabled" = 0;"name" = "PRESENTATIONS";}' \
  '{"enabled" = 0;"name" = "SPREADSHEETS";}' \
  '{"enabled" = 0;"name" = "SOURCE";}' \
  '{"enabled" = 0;"name" = "MENU_DEFINITION";}' \
  '{"enabled" = 0;"name" = "MENU_OTHER";}' \
  '{"enabled" = 0;"name" = "MENU_CONVERSION";}' \
  '{"enabled" = 0;"name" = "MENU_EXPRESSION";}' \
  '{"enabled" = 0;"name" = "MENU_WEBSEARCH";}' \
  '{"enabled" = 0;"name" = "MENU_SPOTLIGHT_SUGGESTIONS";}'

# Load new settings before rebuilding the index
sudo killall mds > /dev/null 2>&1 || true # it restarts itself

# Make sure indexing is enabled for the main volume
sudo mdutil -i on / > /dev/null

# Rebuild the index from scratch
sudo mdutil -E / > /dev/null

###############################################################################
# Terminal                                                                    #
###############################################################################
section "Setting up Terminal"

# Only use UTF-8 in Terminal.app
defaults write com.apple.terminal StringEncodings -array 4

# Set the default profile
open ~/.iterm/Gid\ Solarized\ Dark.terminal
defaults write com.apple.Terminal "Default Window Settings" -string "Gid Solarized Dark";

# Enable “focus follows mouse” for Terminal.app
# i.e. hover over a window and start typing in it without clicking first
# defaults write com.apple.terminal FocusFollowsMouse -bool true

# Enable Secure Keyboard Entry in Terminal.app
# See: https://security.stackexchange.com/a/47786/8918
defaults write com.apple.terminal SecureKeyboardEntry -bool true

# Disable the annoying line marks
defaults write com.apple.Terminal ShowLineMarks -int 0

###############################################################################
# Time Machine                                                                #
###############################################################################
section "Setting up Time Machine"

# Prevent Time Machine from prompting to use new hard drives as backup volume
defaults write com.apple.TimeMachine DoNotOfferNewDisksForBackup -bool true

###############################################################################
# Activity Monitor                                                            #
###############################################################################
section "Setting up Activity Monitor"

# Show the main window when launching Activity Monitor
defaults write com.apple.ActivityMonitor OpenMainWindow -bool true

# Visualize CPU usage in the Activity Monitor Dock icon
defaults write com.apple.ActivityMonitor IconType -int 5

# Show all processes in Activity Monitor
defaults write com.apple.ActivityMonitor ShowCategory -int 0

# Sort Activity Monitor results by CPU usage
defaults write com.apple.ActivityMonitor SortColumn -string "CPUUsage"
defaults write com.apple.ActivityMonitor SortDirection -int 0

###############################################################################
# Contacts, TextEdit, Disk Utility, and QuickTime                             #
###############################################################################
section "Setting up Contacts, TextEdit, Disk Utility, and QuickTime"

# Enable the debug menu in Address Book
# defaults write com.apple.addressbook ABShowDebugMenu -bool true

# Use plain text mode for new TextEdit documents
defaults write com.apple.TextEdit RichText -int 0

# Open a blank document when TextEdit launches, instead of the Open dialog
defaults write com.apple.TextEdit NSShowAppCentricOpenPanelInsteadOfUntitledFile -bool false

# Open and save files as UTF-8 in TextEdit
# defaults write com.apple.TextEdit PlainTextEncoding -int 4
# defaults write com.apple.TextEdit PlainTextEncodingForWrite -int 4

# Enable the debug menu in Disk Utility
# defaults write com.apple.DiskUtility DUDebugMenuEnabled -bool true
# defaults write com.apple.DiskUtility advanced-image-options -bool true

# Auto-play videos when opened with QuickTime Player
defaults write com.apple.QuickTimePlayerX MGPlayMovieOnOpen -bool true

###############################################################################
# Mac App Store                                                               #
###############################################################################
section "Setting up Mac App Store"

# Check for and download updates automatically
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticCheckEnabled -bool true
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticDownload -bool true

# Install security responses and system data files
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate CriticalUpdateInstall -bool true
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate ConfigDataInstall -bool true

# Install macOS updates automatically
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates -bool true

# Update App Store apps automatically
sudo defaults write /Library/Preferences/com.apple.commerce AutoUpdate -bool true

###############################################################################
# Photos                                                                      #
###############################################################################
section "Setting up Photos"

# Prevent Photos from opening automatically when devices are plugged in
defaults -currentHost write com.apple.ImageCapture disableHotPlug -bool true

###############################################################################
# Messages                                                                    #
###############################################################################
section "Setting up Messages"

# Disable automatic emoji substitution (i.e. use plain text smileys)
# defaults write com.apple.messageshelper.MessageController SOInputLineSettings -dict-add "automaticEmojiSubstitutionEnablediMessage" -bool false

# Disable smart quotes as it’s annoying for messages that contain code
# defaults write com.apple.messageshelper.MessageController SOInputLineSettings -dict-add "automaticQuoteSubstitutionEnabled" -bool false

# Disable continuous spell checking
# defaults write com.apple.messageshelper.MessageController SOInputLineSettings -dict-add "continuousSpellCheckingEnabled" -bool false

###############################################################################
# Moom                                                                        #
###############################################################################
section "Setting up Moom"
M=com.manytricks.Moom
# Moom is running from the license step, and writes its own settings back when it quits
osascript -e 'quit app "Moom"' > /dev/null 2>&1 || true
# Stay on 4.2, the last licensed version. We can disable updates, but perhaps just buy a
# new year of licensed updates
# defaults write $M SUEnableAutomaticChecks -bool false
# Run as faceless application
defaults write $M "Application Mode" -int 2
# Set hotkey to CMD+SHIFT+UP (⌘  + ⇧  + ↑)
defaults write $M "Keyboard Controls" -dict \
  Identifier -string "Keyboard Controls" \
  "Key Code" -int 126 \
  "Modifier Flags" -int 11665674 \
  "Visual Representation" -string '\\U21e7\\U2318\\U2191'
defaults write $M "Configuration Grid: Columns" -int 18
defaults write $M "Configuration Grid: Rows" -int 14
# Moom turns on spacing with a gap of 1 on its first launch, unless these say it already did
defaults write $M "Grid Spacing" -bool true
defaults write $M "Grid Spacing: Auto-Enabled Default Spacing" -bool true
defaults write $M "Grid Spacing: Gap" -int 2
defaults write $M "Dismiss After Filling" -bool false
defaults write $M "Dismiss After Moving" -bool false
defaults write $M "Dismiss After Other" -bool false
defaults write $M "Drop Snap" -bool false
defaults write $M Hover -bool true
defaults write $M "Mouse Controls Trigger" -int 1
defaults write $M "Show Cheat Sheet" -bool true
defaults write $M "Stealth Mode" -bool true
# Custom controls (layouts), exported from Moom. The palette refers to them by Identifier.
defaults write $M "Custom Controls (4001)" "$(cat "$DIR/settings/moom-controls.plist")"
defaults write $M Palette -dict \
  3-2 -string 9C22F5EA-A481-4404-BB21-166E20A9774A 3-3 -int 2 \
  4-2 -string E17AFB37-0BB3-4BF3-B652-D15B5432C8B3 4-3 -int 9 \
  5-2 -string 12875232-DED3-4C8A-8E97-1549B68FD7A0 5-3 -int 5 \
  6-5 -int 3 \
  7-2 -string 96EB06D1-DF1E-4044-B37A-A01F4D77E6B8 7-5 -int 7
defaults write $M "Palette: Hidden Items" -array -int 3 -int 7
defaults write $M "Palette Icon Size" -int 18
[ -d /Applications/Moom.app ] && open -g -a Moom

###############################################################################
# Google Chrome                                                               #
###############################################################################
section "Setting up Chrome"

# Disable the all too sensitive backswipe on trackpads
defaults write com.google.Chrome AppleEnableSwipeNavigateWithScrolls -bool false

# Disable the all too sensitive backswipe on Magic Mouse
defaults write com.google.Chrome AppleEnableMouseSwipeNavigateWithScrolls -bool false

# Use the system-native print preview dialog
defaults write com.google.Chrome DisablePrintPreview -bool true

# Expand the print dialog by default
defaults write com.google.Chrome PMPrintingExpandedStateForPrint2 -bool true

###############################################################################
# iterm2.app                                                                  #
###############################################################################
section "Setting up iTerm"

# Load preferences, including every profile, from the dotfiles
defaults write com.googlecode.iterm2 PrefsCustomFolder -string "~/.iterm"
defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true

# Don’t display the annoying prompt when quitting iTerm
defaults write com.googlecode.iterm2 PromptOnQuit -bool false
# Custom icon. An iTerm update replaces the app, so this has to run again after one.
[ -d /Applications/iTerm.app ] && osascript -l JavaScript - ~/.custom-icons/"iTerm Pink.icns" /Applications/iTerm.app > /dev/null << 'JS'
ObjC.import("AppKit")
function run(argv) {
  return $.NSWorkspace.sharedWorkspace.setIconForFileOptions($.NSImage.alloc.initWithContentsOfFile(argv[0]), argv[1], 0)
}
JS

###############################################################################
# Choosy, Tailscale, ChatGPT, and Claude                                      #
###############################################################################
section "Setting up Choosy, Tailscale, ChatGPT, and Claude"
defaults write com.choosyosx.Choosy displayMenuBarItem -bool false
defaults write com.choosyosx.Choosy displayMode -int 1
defaults write io.tailscale.ipn.macsys HideDockIcon -bool true
defaults write com.openai.chat keepAppInDock -bool false
defaults write com.openai.chat appPairingEnabled -bool false
defaults write com.openai.chat messagesViewFontSizeSetting -int 2
# Claude keeps its settings in JSON, and rewrites the file when it quits
killall Claude 2> /dev/null || true
python3 - << 'PY'
import json, os
path = os.path.expanduser("~/Library/Application Support/Claude/claude_desktop_config.json")
os.makedirs(os.path.dirname(path), exist_ok=True)
config = json.load(open(path)) if os.path.exists(path) else {}
config.setdefault("preferences", {})["menuBarEnabled"] = False
json.dump(config, open(path, "w"), indent=2)
PY

if P=$(container_prefs com.if.Amphetamine); then
  section "Setting up Amphetamine"
  defaults write "$P" "Hide Dock Icon" -int 1
  defaults write "$P" "Allow Closed-Display Sleep" -int 1
  defaults write "$P" "Custom Time Single-Use Hours" -string 4
fi
if P=$(container_prefs com.marioiannotta.searchmoji); then # EmojiFinder
  section "Setting up EmojiFinder"
  defaults write "$P" hideAppFromDock -bool true
  defaults write "$P" selectionAction -int 1
fi
if P=$(container_prefs com.davidcaddy.bartunes); then
  section "Setting up BarTunes"
  defaults write "$P" artwork -bool false
fi
if P=$(container_prefs app.pastenow.PasteNow); then
  section "Setting up PasteNow"
  # Key codes and modifiers as Carbon stores them (768 is cmd+shift, 256 is cmd)
  defaults write "$P" shortcutkit-show-interface -dict carbonKeyCode -int 9 carbonModifiers -int 768
  defaults write "$P" shortcutkit-quick-select-list -dict carbonKeyCode -int 8 carbonModifiers -int 768
  defaults write "$P" shortcutkit-select-next-list -dict carbonKeyCode -int 30 carbonModifiers -int 768
  defaults write "$P" shortcutkit-select-previous-list -dict carbonKeyCode -int 33 carbonModifiers -int 768
  defaults write "$P" shortcutkit-reset-state -dict carbonKeyCode -int 15 carbonModifiers -int 256
fi
section "Setting up 1Password"
# 1Password's settings file also holds its account state, so change only these keys
OP_SETTINGS=~/"Library/Group Containers/2BUA8C4S2C.com.1password/Library/Application Support/1Password/Data/settings/settings.json"
if [ -f "$OP_SETTINGS" ]; then
  osascript -e 'quit app "1Password"' > /dev/null 2>&1 || true
  python3 - "$OP_SETTINGS" << 'PY'
import json, sys
settings = json.load(open(sys.argv[1]))
settings["security.autolock.minutes"] = 60
settings["developers.experience.enabled"] = True
json.dump(settings, open(sys.argv[1], "w"), indent=2)
PY
  open -g -a 1Password
fi

###############################################################################
# Kill affected applications                                                  #
###############################################################################
section "Restarting affected applications"

# Not killing terminal because this script is likely running in terminal and is not the final step
for app in "Activity Monitor" \
  "Calendar" \
  "cfprefsd" \
  "Contacts" \
  "Dock" \
  "Finder" \
  "Google Chrome" \
  "Mail" \
  "Messages" \
  "Photos" \
  "Safari" \
  "SystemUIServer"; do
    killall "$app" > /dev/null 2>&1 || true # not every app is running
done

###############################################################################
# Startup Items                                                               #
###############################################################################
section "Setting up Startup"

# Login items from System Events, separate from each app's own "Launch at login" checkbox,
# which only the app can turn on. So that checkbox shows off, though the app still starts.
for APP in "Choosy" "BarTunes" "Moom"; do # "Rocket"
    [ -d "/Applications/$APP.app" ] || continue
    osascript -e "tell application \"System Events\" to make login item at end with properties {path:\"/Applications/$APP.app\", hidden:false}" > /dev/null
done

###############################################################################
# Keyboard                                                                    #
###############################################################################
# macOS stores modifier key mappings per keyboard, so set this one by hand
open "x-apple.systempreferences:com.apple.Keyboard-Settings.extension"
manual_step "In Keyboard settings, click **Keyboard Shortcuts…**, then **Modifier Keys**, and map **Caps Lock** to **Control**."
