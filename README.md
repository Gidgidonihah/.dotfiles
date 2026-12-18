# .dotfiles

This is my home public home directory and all the things I need to set up a new system the way I like.
This started based off the excellent [.dotfiles by Mathias Bynens](https://github.com/mathiasbynens/dotfiles)
and has since grown.

## Installation

If you are setting up a new system, you can simply run:
```
/bin/bash <(curl -fsSL https://raw.githubusercontent.com/Gidgidonihah/.dotfiles/main/.install/init.sh)
```

If you would like to simply apply the dotfiles:
```
/bin/bash <(curl -fsSL https://raw.githubusercontent.com/Gidgidonihah/.dotfiles/main/.install/dotfiles.sh)
```
The script asks whether to clone with ssh or https. Add `-y` to either command to accept
every prompt's default (ssh, in this case, or https if GitHub doesn't accept the SSH key yet).
With `-y`, a question with no default gets an empty answer, and yes/no questions take their
default, which is no for each of them.
Manual steps and the App Store apps are skipped, and so is the GPG key, since it needs an email.

## Testing the installer

Test installer changes in a [Tart](https://tart.run) macOS VM before running them on a real Mac.
The installer pulls its scripts from GitHub, so push the changes first.

### Making a clean VM (once)

1. Get a vanilla macOS image, sized for everything the installer adds:
   ```
   brew install cirruslabs/cli/tart
   tart clone ghcr.io/cirruslabs/macos-golden-gate-vanilla:27.2 dotfiles-test-clean
   tart set dotfiles-test-clean --disk-size 100
   ```
2. Boot it with `tart run dotfiles-test-clean`, and log in as `admin` with the password `admin`.
   In its Terminal, grow the disk into the new space with
   `sudo diskutil apfs resizeContainer disk0s2 0`.
3. Save a `~/go` script in the VM that runs the installer and logs its output to
   `~/install.log`. Make it executable with `chmod +x ~/go`.
   ```
   #!/bin/bash
   script ~/install.log /bin/bash -c "/bin/bash <(curl -fsSL https://raw.githubusercontent.com/Gidgidonihah/.dotfiles/main/.install/init.sh) $*"
   ```
4. Shut the VM down. `dotfiles-test-clean` stays untouched from here on.

### Each test run

1. Make a fresh copy of the clean VM, and start it:
   ```
   tart delete dotfiles-test; tart clone dotfiles-test-clean dotfiles-test
   tart run dotfiles-test
   ```
2. Log in as `admin`, open Terminal, and run `./go`, or `./go -y` to accept every default.
   The first run stops for Full Disk Access: drag Terminal into the list, choose
   **Quit & Reopen**, then run `./go` again.
3. Read the results from the host, with the password `admin`:
   ```
   scp admin@$(tart ip dotfiles-test):install.log .
   ssh admin@$(tart ip dotfiles-test)
   ```
   For example, `dockutil -L` over ssh lists the Dock.

The VM can't sign in to the App Store, so the App Store apps can't be tested this way.
When you're done, run `tart stop dotfiles-test` and `tart delete dotfiles-test`.

## Personal TODO

### Vim tweaks, updates and things to try

- [ ] See .config/nvim/init.vim
- [ ] Find a better tool than coc?
    * Seems like I run into issues every time I have to set it up again
    * https://www.reddit.com/r/neovim/comments/14pvyo4/why_is_nobody_using_coc_anymore/
- [ ] Install coc extensions automatically on setup (maybe `nvim +CocInstall ...`)
    * https://github.com/neoclide/coc.nvim/wiki/Install-coc.nvim
- [ ] Is there a better way?
    * https://github.com/nicolashery/mac-dev-setup
    * https://github.com/thoughtbot/laptop
    * https://github.com/adamisntdead/DevMyMac
- [ ] Be secure
    * https://github.com/drduh/macOS-Security-and-Privacy-Guide
- [ ] Make things more awesome
    * https://github.com/iCHAIT/awesome-macOS
