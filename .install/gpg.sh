#!/bin/bash

# Set up GPG
# Default to the SSH key's email
EMAIL=$(ask "Which email should the GPG key use?" "$(awk '{print $3; exit}' ~/.ssh/*.pub 2> /dev/null)")
if [[ -z $EMAIL ]]; then
  warn "Skipping the GPG key, since it needs an email"
  return 0
fi
NAME='Jason Weir'

# Generate the key without input
cat > /tmp/gpg-key-script <<EOF
     %echo Generating a new key
     Key-Type: RSA
     Key-Length: 4096
     Name-Real: $NAME
     Name-Email: $EMAIL
     Expire-Date: 0
     # Do a commit here, so that we can later print "done" :-)
     %commit
     %echo done
EOF
chmod 700 ~/.gnupg
gpg --batch --gen-key /tmp/gpg-key-script

# Get the key id
KEY=$(gpg -K --keyid-format SHORT | grep -i "sec.*rsa" | sed "s/sec.*\/\([^ ]*\) .*/\1/")

info "Key ID: $KEY"

# Allow adding additional emails to the key
while confirm "Add another (work) email to the key?"; do
  NEW_EMAIL=$(ask "Email")
  {
    echo adduid
    echo $NAME
    echo $NEW_EMAIL
    echo ''
    echo O
    echo quit
    echo y
  } | gpg --command-fd=0 --status-fd=1 --edit-key $KEY
done

# Cause pinentry-mac UI to appear allowing us to store the passphrase in osx keychain
gpg --encrypt --sign --armor -u $KEY -r $EMAIL /tmp/gpg-key-script

# Copy the public key to the clipboard
gpg --armor --export $KEY | pbcopy

# Open up github for easy entry
open https://github.com/settings/keys
manual_step "Your public key is on the clipboard. Add it to GitHub as a **New GPG key**."

# Set github to sign with gpg
git config --file ~/.gitconfig.local.inc gpg.program $(which gpg)
git config --file ~/.gitconfig.local.inc user.signingkey $KEY
git config --file ~/.gitconfig.local.inc commit.gpgsign true

# clean up left over files
rm -f /tmp/gpg-key-script*
