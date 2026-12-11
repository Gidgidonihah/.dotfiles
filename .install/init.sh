#!/bin/bash

if [ -d /tmp/.install ] || [ -d ~/.install ]; then
  echo "It appears the installation has already been run. This installation script is not idempotent"
  exit 1
fi

# Install the Xcode Command Line Tools (for git) and wait for them. Homebrew's own
# attempt can fail, then lets you continue before the install has finished.
if [ ! -x /Library/Developer/CommandLineTools/usr/bin/git ]; then
  echo "Installing the Xcode Command Line Tools. Click Install in the dialog that opens."
  xcode-select --install
  until [ -x /Library/Developer/CommandLineTools/usr/bin/git ]; do sleep 5; done
fi

echo "Installing Homebrew"
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
# Adjust the the path to include brew, regardless of silicon (install location)
source /dev/stdin <<< "$(curl -fsSL https://raw.githubusercontent.com/Gidgidonihah/.dotfiles/main/.profile.d/brew.sh)";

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
