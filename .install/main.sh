#!/bin/bash

# Get our source location
DIR="${BASH_SOURCE%/*}"
if [[ ! -d "$DIR" ]]; then DIR="$PWD"; fi
DIR=$(cd "$DIR" && pwd) # absolute, since steps cd

# Source our helpful functions
for f in "$DIR"/lib/*.sh; do source "$f"; done

banner "🥤 Gidgidonihah's dotfiles" "Setting up a fresh Mac"

# Ask for the password once and keep sudo alive until the install ends, so a
# password prompt never hides behind a spinner
info "Enter your password for the steps that need sudo"
sudo -v
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

STEPS=(
  "brew.sh|Homebrew packages"
  "mas.sh|Mac App Store apps"
  "npm.sh|Global npm packages"
  "ssh.sh|SSH key for GitHub"
  "dotfiles.sh|Dotfiles" # after ssh.sh, so the key can be on GitHub first
  "claude.sh|Claude Code"
  "repos.sh|Personal repos"
  "gpg.sh|GPG key"
  "macOS.sh|macOS settings"
  "misc-steps.sh|Fonts and manual steps"
)

SUMMARY=$'Step\tResult\tTime'
FAILURES=""
export FAILURES_LOG="${TMPDIR:-/tmp}/install-failures.log"
for i in "${!STEPS[@]}"; do
  FILE=${STEPS[$i]%%|*}
  TITLE=${STEPS[$i]#*|}
  step $((i + 1)) ${#STEPS[@]} "$TITLE"
  : > "$FAILURES_LOG"
  START=$SECONDS
  # A subshell per step, so one step's variables and cd can't leak into the next.
  # The ERR trap records each failed command for the summary.
  (
    # Skip failed returns: spin logs its own failures, and bash then reports the trap's own line
    trap section EXIT # end a section spinner left running
    trap 'c=$BASH_COMMAND; case $c in return* | *BASH_COMMAND* | *\$c*) ;; *) grep -qxF -- "$c" "$FAILURES_LOG" || echo "$c" >> "$FAILURES_LOG" ;; esac' ERR
    . "$DIR/$FILE"
  )
  [[ $? == 130 ]] && exit 130 # ctrl-c at a prompt
  TIME=$(printf '%d:%02d' $(((SECONDS - START) / 60)) $(((SECONDS - START) % 60)))
  COUNT=$(grep -c . "$FAILURES_LOG")
  if [[ $COUNT == 0 ]]; then
    SUMMARY+=$'\n'"$TITLE"$'\t✓\t'"$TIME"
  else
    SUMMARY+=$'\n'"$TITLE"$'\t✗ '"$COUNT failed"$'\t'"$TIME"
    FAILURES+=$'\n'"## $TITLE"$'\n'"$(sed 's/^/- `/; s/$/`/' "$FAILURES_LOG")"$'\n'
  fi
done
rm -f "$FAILURES_LOG"

echo
gum table --print --separator $'\t' --border rounded --border.foreground 99 \
  --header.foreground 212 <<< "$SUMMARY"
[[ $FAILURES ]] && gum format -- "# Failed commands"$'\n'"$FAILURES"

info "Done. Some of these changes need a logout or restart to take effect."
confirm "Log out now?" \
  && osascript -e 'tell application "loginwindow" to  «event aevtrlgo»' > /dev/null 2>&1
