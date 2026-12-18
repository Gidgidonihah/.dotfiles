#!/bin/bash

# Install Apps from Mac App Store
# -y skips signing in to the App Store, and mas waits forever without it
if [[ $ACCEPT_DEFAULTS ]]; then
  warn "Skipping the App Store apps, since -y skips signing in to the App Store"
  return 0
fi
open /System/Applications/App\ Store.app
manual_step "Sign in to the **App Store**."
EXPIRED_APPS=(
  '498944723 - JPEGmini (2.2.1)'
  '413965349 - Soulver (2.6.8)'
  '415739978 - The Secret of Monkey Island: SE'
  '880001334 - Reeder (3.2.1)'
  '407963104 - Pixelmator Classic (3.9.8)'
  '425955336 - Skitch - Snap. Mark up. Share. (2.9)'
  '1054607607 - Helium (2.0)'
)

warn "These apps are no longer on the App Store. If you bought them, install them by hand:"
printf '  %s\n' "${EXPIRED_APPS[@]}"
confirm "Would you like to open the purchase history on the Mac App Store?" && open /System/Applications/App\ Store.app

APPS=(
    '1457744893 # EmojiFinder'
    '937984704 # Amphetamine'
    '444425546 # BarTunes'
    '427475982 # BreakTime'
    '411643860 # DaisyDisk'
    '1438243180 # Dark Reader'
    '361285480 # Keynote'
    '361304891 # Numbers'
    '429449079 # Patterns'
    '1552536109 # PasteNow'
    '1289583905 # Pixelmator Pro'
    '1662217862 # Wipr'
    '497799835 # Xcode'
    # Dropped, but kept for reference
    # '1006739057 # NepTunes' # Asks to pay for pro for the features I used
)

multi_select_from_list "Mac App Store apps" "${APPS[@]}"

for i in "${!selected_packages[@]}"; do
  spin "Installing ${selected_labels[$i]}" mas install "${selected_packages[$i]}"
done


# AppleScript needs Accessibility access to click through other apps' windows.
# The first attempt makes macOS add the terminal to the Accessibility list.
has_accessibility() {
    osascript -e 'tell application "System Events" to get name of menu bar items of menu bar 1 of process "Finder"' > /dev/null 2>&1
}
if ! has_accessibility; then
    open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
    until has_accessibility; do
        manual_step "In System Settings, turn on **${TERM_PROGRAM:-your terminal}** under **Privacy & Security > Accessibility**."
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
    manual_step "In Safari's Extensions settings, turn on: **$(IFS=,; echo "${EXTENSIONS[*]}" | sed 's/,/, /g')**"
fi
