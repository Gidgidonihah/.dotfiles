#!/bin/bash

# Clone dotfiles repo (with all submodules)
echo "🥤   Cloning dotfiles"

PROTOCOL=ssh
if [[ " $* " != *" -y "* ]]; then
  read -r -p "Clone with ssh or https? (ssh) " PROTOCOL
fi
if [[ $PROTOCOL == https ]]; then
  REPO=https://github.com/Gidgidonihah/.dotfiles.git
else
  REPO=git@github.com:Gidgidonihah/.dotfiles.git
fi

# Check the repo out in place, so folders that already exist (like ~/.config) are merged
git clone -q --no-checkout "$REPO" ~/.dotfiles
mv ~/.dotfiles/.git ~/.git
rmdir ~/.dotfiles
git -C ~ checkout -f
git -C ~ submodule update --init --recursive --jobs 8
