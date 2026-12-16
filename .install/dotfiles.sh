#!/bin/bash

# Clone dotfiles repo (with all submodules)
echo "🥤   Cloning dotfiles"

PROTOCOL=ssh
if [[ " $* " != *" -y "* ]]; then
  read -r -p "Clone with ssh or https? (ssh) " PROTOCOL
fi
if [[ $PROTOCOL != https ]] && ! ssh -o StrictHostKeyChecking=accept-new -T git@github.com 2>&1 | grep -q 'successfully authenticated'; then
  echo "GitHub doesn't accept this SSH key yet, so cloning with https"
  PROTOCOL=https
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
# The checked-out .gitconfig rewrites GitHub URLs to SSH. Ignore it, since the
# submodules are public and the SSH key may not be on GitHub yet.
GIT_CONFIG_GLOBAL=/dev/null git -C ~ submodule update --init --recursive --jobs 8
