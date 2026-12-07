# .dotfiles

This is my home public home directory and all the things I need to set up a new system the way I like.
This started based off the excellent [.dotfiles by Mathias Bynens](https://github.com/mathiasbynens/dotfiles)
and has since grown.

## Installation

If you are setting up a new system, you can simply run:
```
/bin/bash <(curl -fsSL https://raw.githubusercontent.com/Gidgidonihah/.dotfiles/master/.install/init.sh)
```

If you would like to simply apply the dotfiles:
```
/bin/bash <(curl -fsSL https://raw.githubusercontent.com/Gidgidonihah/.dotfiles/master/.install/dotfiles.sh)
```
Please note that by default that script uses ssh to clone.
You may want to copy and use https if you don't have access.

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
- [ ] Find a clipboard manager you like at a good price point
    * https://maccy.app
    * https://pasteapp.io
    * https://techpp.com/2022/01/11/best-clipboard-managers-for-mac/#1_Paste_-_Clipboard_Manager
    * https://www.slant.co/topics/2622/~best-clipboard-managers-for-mac
- [ ] Make things more awesome
    * https://github.com/iCHAIT/awesome-macOS
