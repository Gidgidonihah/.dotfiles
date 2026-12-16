#!/bin/bash

# Install Apps from Mac App Store
echo "🥤   Installing MAS Apps"

open /System/Applications/App\ Store.app
enter_to_continue "Press sign in to the mac app store."
confirm_to_continue "Have you signed into the mac app store?"

echo "Installing from Mac App Store"
EXPIRED_APPS=(
  '498944723 - JPEGmini (2.2.1)'
  '413965349 - Soulver (2.6.8)'
  '415739978 - The Secret of Monkey Island: SE'
  '880001334 - Reeder (3.2.1)'
  '407963104 - Pixelmator Classic (3.9.8)'
  '568494494 - Pocket (1.8.1)'
  '425955336 - Skitch - Snap. Mark up. Share. (2.9)'
  '1384080005 - Tweetbot (3.1)'
  '1054607607 - Helium (2.0)'
)

echo """
The following apps are no longer available on the mac app store.
If you have previously purchased them and would like to install them, you must do so manually.
"""
for APP in "${EXPIRED_APPS[@]}"; do
    echo $APP
done
confirm "Would you like to open the purchase history on the Mac App Store?" && open /System/Applications/App\ Store.app

echo "Installing from Mac App Store"
APPS=(
    '1457744893 # EmojiFinder'
    '937984704 # Amphetamine'
    '444425546 # BarTunes'
    '427475982 # BreakTime'
    '411643860 # DaisyDisk'
    '1438243180 # Dark Reader'
    '361285480 # Keynote'
    '1006739057 # NepTunes'
    '361304891 # Numbers'
    '429449079 # Patterns'
    '1552536109 # PasteNow'
    '1289583905 # Pixelmator Pro'
    '1662217862 # Wipr'
    '497799835 # Xcode'
)

multi_select_from_list "Mac App Store apps" "${APPS[@]}"

echo "🥤   Installing: ${selected_packages[@]}"
for APP in "${selected_packages[@]}"; do
  mas install $APP
done


if [[ " ${selected_packages[*]} " =~ " 568494494 " ]]; then
    open /Applications/Pocket.app
    enter_to_continue "Please log into Pocket"
    confirm_to_continue "Have you logged into Pocket?"
fi

if [[ " ${selected_packages[*]} " =~ " 1384080005 " ]]; then
    open /Applications/Tweetbot.app
    enter_to_continue "Please log into Tweetbot"
    confirm_to_continue "Have you logged into Tweetbot?"
fi

# AppleScript needs Accessibility access to click through other apps' windows.
# The first attempt makes macOS add the terminal to the Accessibility list.
has_accessibility() {
    osascript -e 'tell application "System Events" to get name of menu bar items of menu bar 1 of process "Finder"' > /dev/null 2>&1
}
if ! has_accessibility; then
    open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
    until has_accessibility; do
        enter_to_continue "In System Settings, turn on ${TERM_PROGRAM:-your terminal} under Privacy & Security > Accessibility"
        sleep 1
    done
fi

EXTENSIONS=()
[[ " ${selected_packages[*]} " =~ " 1662217862 " ]] && EXTENSIONS+=("Wipr (all 3)")
[[ " ${selected_packages[*]} " =~ " 1438243180 " ]] && EXTENSIONS+=("Dark Reader")
if [[ ${#EXTENSIONS[@]} -gt 0 ]]; then
    osascript > /dev/null <<'END'
tell application "Safari" to activate
delay 1
tell application "System Events" to tell process "Safari"
    keystroke "," using command down
    repeat 50 times
        if exists button "Extensions" of toolbar 1 of window 1 then exit repeat
        delay 0.2
    end repeat
    click button "Extensions" of toolbar 1 of window 1
end tell
END
    confirm_to_continue "Have you turned on these Safari extensions: $(IFS=,; echo "${EXTENSIONS[*]}" | sed 's/,/, /g')?"
fi
