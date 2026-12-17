#!/bin/bash

# Create an SSH key and prompt to add it to github

mkdir -p ~/.ssh
# GitHub's published host key, so the first clone doesn't stop to ask about it
echo 'github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl' >> ~/.ssh/known_hosts

# Prompt for settings
KEYFILE=$(ask "Where should the SSH key be saved?" "${HOME}/.ssh/id_rsa")
EMAIL=$(ask "Which email should the key be tied to?")

# Generate a new key - you will be prompted for a password
ssh-keygen -t rsa -b 4096 -C "$EMAIL" -f $KEYFILE

# Add that key to the ssh-agent
eval "$(ssh-agent -s)"
ssh-add --apple-use-keychain $KEYFILE
open https://github.com/settings/keys
manual_step "Sign in to **GitHub** in the browser first, so 1Password doesn't overwrite the key on your clipboard."

# Copy the public key
pbcopy < $KEYFILE.pub
gum style --foreground 212 "$(cat $KEYFILE.pub)"

# Setup the config file
echo "Host *
  AddKeysToAgent yes
  UseKeychain yes" > ~/.ssh/config

manual_step "Your public key is on the clipboard. Add it to GitHub as a **New SSH key**."
