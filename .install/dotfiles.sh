#!/bin/bash

# Clone dotfiles repo (with all submodules)
PROTOCOL=ssh
[[ $ACCEPT_DEFAULTS ]] || PROTOCOL=$(echo >&2; gum choose --header "Clone the dotfiles with" ssh https)
if [[ $PROTOCOL != https ]] && ! ssh -o StrictHostKeyChecking=accept-new -T git@github.com 2>&1 | grep -q 'successfully authenticated'; then
  warn "GitHub doesn't accept this SSH key yet, so cloning with https"
  PROTOCOL=https
fi
if [[ $PROTOCOL == https ]]; then
  REPO=https://github.com/Gidgidonihah/.dotfiles.git
else
  REPO=git@github.com:Gidgidonihah/.dotfiles.git
fi

# Check the repo out in place, so folders that already exist (like ~/.config) are merged
spin "Cloning the dotfiles" git clone -q --no-checkout "$REPO" ~/.dotfiles
mv ~/.dotfiles/.git ~/.git
rmdir ~/.dotfiles
spin "Checking out the dotfiles" git -C ~ checkout -f -q
# The checked-out .gitconfig rewrites GitHub URLs to SSH. Ignore it, since the
# submodules are public and the SSH key may not be on GitHub yet.
spin "Cloning the submodules" env GIT_CONFIG_GLOBAL=/dev/null git -C ~ submodule update --init --recursive --jobs 8
