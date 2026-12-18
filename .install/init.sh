#!/bin/bash

if [ -d /tmp/.install ] || [ -d ~/.install ]; then
  echo "It appears the installation has already been run. This installation script is not idempotent"
  exit 1
fi

# macOS.sh writes protected settings, which needs Full Disk Access. The terminal
# only gets it after a restart, so check before anything is installed.
# macOS has no prompt for it, so show the terminal in Finder, ready to drag into the list.
if /bin/ls "$HOME/Library/Safari" 2>&1 | grep -q 'Operation not permitted'; then
  case $TERM_PROGRAM in
    iTerm.app) TERMINAL_APP=/Applications/iTerm.app ;;
    *) TERMINAL_APP=/System/Applications/Utilities/Terminal.app ;;
  esac
  open "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"
  open -R "$TERMINAL_APP"
  echo "Drag ${TERMINAL_APP##*/} from Finder into the Full Disk Access list, turn it on, choose Quit & Reopen, then run this again."
  exit 1
fi

# Install the Xcode Command Line Tools (for git) and wait for them. Homebrew's own
# attempt can fail, then lets you continue before the install has finished.
if [ ! -x /Library/Developer/CommandLineTools/usr/bin/git ]; then
  echo "Installing the Xcode Command Line Tools. Click Install in the dialog that opens."
  xcode-select --install
  until [ -x /Library/Developer/CommandLineTools/usr/bin/git ]; do sleep 5; done
fi

# Ask for the password once, before Homebrew, and keep sudo alive until the install ends
echo "Enter your password for the steps that need sudo"
sudo -v
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

echo "Installing Homebrew"
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
# Adjust the the path to include brew, regardless of silicon (install location)
source /dev/stdin <<< "$(curl -fsSL https://raw.githubusercontent.com/Gidgidonihah/.dotfiles/main/.profile.d/brew.sh)";

# The rest of the install uses gum for its prompts, spinners and headers
brew install --quiet gum

# Sparse clone of install scripts to /tmp
# See https://stackoverflow.com/questions/600079/how-do-i-clone-a-subdirectory-only-of-a-git-repository/52269934#52269934
cd /tmp
git clone \
  --depth 1  \
  --filter=blob:none  \
  --sparse \
  https://github.com/Gidgidonihah/.dotfiles.git \
;
cd .dotfiles
git sparse-checkout set .install

cd .install

./main.sh "$@"
