# VIM notes

Below are some notes I made when going through my vim config years ago with a co-worker.
They undoubtedly are outdated, but I wanted to keep them around. I'd actually love to turn
this into a sharpen the saw talk, but maybe one day. Meantime, here are the notes.

I use Neovim now. `~/.config/nvim/init.vim` sources `~/.vimrc`, and the plugins live in
`~/.vim/pack/`, so most of these notes still apply.

Vim with no config has none of the niceties, but all of the power. For example, opening
HUGE files isn't a problem. To start without my config:
```
nvim --clean
```

<!-- toc -->

- [Resources](#resources)
- [Vim as Language](#vim-as-language)
- [Basics](#basics)
  * [Searching](#searching)
    + [Replacing](#replacing)
  * [Moving](#moving)
    + [By word](#by-word)
    + [Page movement](#page-movement)
  * [Deleting](#deleting)
  * [Undo and Redo](#undo-and-redo)
  * [Repeating](#repeating)
  * [Copy and Paste](#copy-and-paste)
- [Buffers are awesome](#buffers-are-awesome)
  * [Open multiple files (in buffers) at once](#open-multiple-files-in-buffers-at-once)
  * [They act like tabs.](#they-act-like-tabs)
  * [You can run a vim command against multiple buffers at once](#you-can-run-a-vim-command-against-multiple-buffers-at-once)
  * [You can switch between them easily](#you-can-switch-between-them-easily)
- [Plugins](#plugins)
  * [Installation](#installation)
  * [General Usage Plugins](#general-usage-plugins)
  * [Domain Specific Plugins](#domain-specific-plugins)
  * [Colorschemes](#colorschemes)
- [Other topics to cover](#other-topics-to-cover)
  * [Marks](#marks)
  * [Macros](#macros)
  * [Other](#other)
- [My Vim Config](#my-vim-config)

<!-- tocstop -->

## Resources
* https://danielmiessler.com/study/vim/
* https://www.labnol.org/internet/learning-vim-for-beginners/28820/
* https://statico.github.io/vim2.html

## Vim as Language
See  https://danielmiessler.com/study/vim/#language

## Basics
* `J`: join lines
* `vi file`: open your file in vim
* `:w`: write your changes to the file
* `:q!`: get out of vim (quit), but without saving your changes (!)
* `:wq`: write your changes and exit vim
* `:saveas ~/some/path/`: save your file to that location
* `ZZ`: a faster way to do :wq
* `v`: enter visual mode
* `Ctrl-v`: enter visual block mode

### Searching
`/yoursearchterm`: Basic search
`n`: Next match
`N`: Previous match
`*`: Search for the word under the cursor

#### Replacing
* `:s /foo/bar/g` Change "foo" to "bar" on the CURRENT line
* `:%s /foo/bar/g` Change "foo" to "bar" on EVERY line

### Moving
* `j`: move down one line
* `k`: move up one line
* `h`: move left one character
* `l`: move right one character
* `0`: move to the beginning of the line
* `$`: move to the end of the line
* `^`: move to the first non-blank character in the line

#### By word
* `w`: move forward one word
* `b`: move back one word
* `e`: move to the end of your word
* `W`: move forward one big word
* `B`: move back one big word

#### Page movement
* `H`: move to the top of the screen
* `M`: move to the middle of the screen
* `L`: move to the bottom of the screen
* `123g`: move to line 123
* `gg`: go to the top of the file
* `G`: go to the bottom of the file
* `Ctrl-U`: move up half a screen
* `Ctrl-D`: move down half a screen
* `Ctrl-F`: page down
* `Ctrl-B`: page up

### Deleting
* `x`: exterminate (delete) the character under the cursor
* `X`: exterminate (delete) the character before the cursor
* `dm`: delete whatever you define as a movement, e.g. a word, or a sentence, or a paragraph.
* `dd`: delete the current line
* `dt.`: delete delete from where you are to the period
* `D`: delete to the end of the line

### Undo and Redo
* `u`: undo your last action.
* `Ctrl-r`: redo the last action

### Repeating
`.` allows you to repeat the last command
`dw`: deletes a word
`5.`: delete 5 more words

### Copy and Paste
* `y`: yank (copy) whatever's selected
* `yy`: yank the current line
* `p`: paste the copied (or deleted) text after the current cursor position
* `P`: paste the copied (or deleted) text before the current cursor position



## Buffers are awesome

### Open multiple files (in buffers) at once
```
vi <path to file 1> <path to file 2> …
```

### They act like tabs.
If you use my setup (plugin: vim-airline), they actually show up AS tabs.
They can be fuzzy found with fzf (`<leader>T`). `:ls` will show open buffers.
With the right settings you can switch between them without saving and they keep a history.
`:e <path to file>`
`:b3`
`:bd 4 5 6`

### You can run a vim command against multiple buffers at once
```
:bufdo %s/searchterm/replacement/ge #(G= global, e=no error if no match)
:bufdo w
```

Can also be done in one command:
```
:bufdo %s/searchterm/replacement/g | update
```
There are of course different tools for this.
`sed` might be better for a search/replace across multiple files.

### You can switch between them easily
* `:bnext`
* `:bprevious`

## Plugins

### Installation
Plugins are installed with vim's native package manager, as git submodules.
Plugins in `start/` load automatically. Plugins in `opt/` load only when `.vimrc` runs
`packadd` on them, which is how the Neovim-only plugins are loaded.
For example, I installed the vim-test plugin with:
```
cd ~/.vim/pack/git-plugins/start
git submodule add https://github.com/vim-test/vim-test.git
```

### General Usage Plugins

#### [fzf.vim](https://github.com/junegunn/fzf.vim) (general)
Fuzzy find files, buffers, lines and more. `Ctrl-p` finds files, `<leader>T` finds open
buffers.

#### [coc.nvim](https://github.com/neoclide/coc.nvim) (general, Neovim)
Completion, go to definition and other language server features.

#### [ale](https://github.com/dense-analysis/ale) (general)
Asynchronous linting and syntax checking.
Lints your file and checks syntax without getting in your way.

#### [vim-airline](https://github.com/vim-airline/vim-airline) (general)
A status line at the bottom, and a tab line at the top that shows open buffers.
Easily configured to show the information you want.

#### [vim-airline-themes](https://github.com/vim-airline/vim-airline-themes) (general)
Themes for the airline plugin. I use `simple`.

#### [indent-blankline.nvim](https://github.com/lukas-reineke/indent-blankline.nvim) (general, Neovim)
Shows indentation levels.

#### [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) (general, Neovim)
Treesitter-based syntax highlighting.

#### [mini.nvim](https://github.com/echasnovski/mini.nvim) (general, Neovim)
A collection of small, independent modules.

#### [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim) (general, Neovim)
A terminal you can toggle open and closed. vim-test runs tests in it.

#### [vim-test](https://github.com/vim-test/vim-test) (general)
Run tests from vim. `tn` runs the nearest test, `tf` runs the file.

#### [vim-grepper](https://github.com/mhinz/vim-grepper) (general)
Search with git grep and other tools. `<leader>x` searches for the word under the cursor.

#### [vim-fugitive](https://github.com/tpope/vim-fugitive) (git)
Work with git from within vim.

#### [codeium.vim](https://github.com/Exafunction/codeium.vim) (general)
AI completion. It's in `opt/`, so load it for a session with `:packadd codeium.vim`.

#### [commentary](https://github.com/tpope/vim-commentary) (general)
Comment and uncomment lines with `gc`.

#### [FastFold](https://github.com/Konfekt/FastFold) (general)
Makes computing folds faster.

#### [LargeFile](https://github.com/vim-scripts/LargeFile) (general)
Makes working with large files in vim supposedly faster.

#### [loremipsum](https://github.com/vim-scripts/loremipsum) (general)
A dummy text generator.

#### [shuffle.vim](https://github.com/vim-scripts/shuffle.vim) (general)
Do a random shuffle of lines.

#### [taglist.vim](https://github.com/vim-scripts/taglist.vim) (general)
Source code browser. Toggle it with `F3` or `Ctrl-t`.

#### [undotree](https://github.com/mbbill/undotree) (general)
Visual tree for undo history. Because vim keeps your undo/redo history as a tree,
you can redo things after you've undone them and gone down a different branch.
Toggle it with `F5`.

#### [vim-minimap](https://github.com/severin-lemaignan/vim-minimap) (general)
A minimap of the current buffer.

#### [vim-repeat](https://github.com/tpope/vim-repeat) (general)
Allows repeating plugin maps with `.`.
I installed it for use with vim-surround.

#### [vim-surround](https://github.com/tpope/vim-surround) (general)
Makes changing surrounding characters easy. Quickly change a `'` to a `"` surrounding a word or sentence with 3 keypresses.
Or braces to brackets. Spaces or no spaces. Even wrap html tags around things.


### Domain Specific Plugins

#### [csscomplete.vim](https://github.com/othree/csscomplete.vim) (css)
Up to date CSS completion.

#### [csv.vim](https://github.com/chrisbra/csv.vim) (csv)
Makes working with CSVs a touch nicer.

#### [html5.vim](https://github.com/othree/html5.vim) (html)
HTML5 and inline SVG omnicomplete function, indent and syntax for Vim

#### [python.vim](https://github.com/vim-scripts/python.vim) (python)
Adds a few niceties for python dev.

#### [SimpylFold](https://github.com/tmhedberg/SimpylFold) (python)
Makes folding in python, super easy.

#### [vim-fold-rspec](https://github.com/rlue/vim-fold-rspec) (ruby)
Folding for RSpec files.

#### [vim-javascript](https://github.com/pangloss/vim-javascript) (javascript)
Improved javascript indentation and syntax support.

#### [vim-go](https://github.com/fatih/vim-go) (go)
Go development support.

#### [swift.vim](https://github.com/keith/swift.vim) (swift)
Swift syntax and indentation.

#### [vim-gdscript3](https://github.com/calviken/vim-gdscript3) (godot game development)
Adds syntax highlighting and completion for GDScript.

#### [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) (markdown, Neovim)
Renders markdown in the buffer: headings, lists, checkboxes, tables, code blocks and
callouts. The line under the cursor shows raw text. Toggle it with `<leader>md`.
Neovim's built-in markdown support adds `gO` for an outline of the headings (like a
table of contents) and `]]`/`[[` to jump between headings.

#### [vim-table-mode](https://github.com/dhruvasagar/vim-table-mode) (markdown)
Makes dealing with markdown tables super simple and NOT a nightmare.

#### [vim-terraform](https://github.com/hashivim/vim-terraform) (terraform)
Terraform syntax highlighting.

#### [vim-toml](https://github.com/cespare/vim-toml) (toml)
TOML syntax highlighting.

#### [vim-dbml](https://github.com/jidn/vim-dbml) (dbml)
DBML syntax highlighting.

#### [vim-lark-syntax](https://github.com/lark-parser/vim-lark-syntax) (lark)
Syntax highlighting for Lark grammars.

#### [vim-plist](https://github.com/darfink/vim-plist) (plist)
Read and write macOS property list files, binary ones included.

### Colorschemes

[nebulous.nvim](https://github.com/Yagua/nebulous.nvim) is the active one, set in
`~/.vim/lua/user/colorscheme.lua`. These are installed too:
[base16-nvim](https://github.com/RRethy/base16-nvim),
[dracula.nvim](https://github.com/Mofiqul/dracula.nvim),
[monokai.nvim](https://github.com/tanvirtin/monokai.nvim),
[onedarkpro.nvim](https://github.com/olimorris/onedarkpro.nvim),
[sonokai](https://github.com/sainnhe/sonokai) and
[vim-colors-solarized](https://github.com/altercation/vim-colors-solarized).

## Other topics to cover

* `cd` & `lcd`
* visual block mode
  * visual block search/replace
* Leveraging GitHub for backup and portability
* :read <filename>
* j to join lines with a space
* Block editing
* ~ will change case
* My personal vim config
* Piping into vim
* marks
* macros

### Marks

You can mark a spot in your file to be able to come back to real easy like. m+mark name
(i.e. ma ) will mark the location of the cursor. Navigate, do other things, the hit 'a and
you’ll be back at your mark.

### Macros

The other thing that I use every once in a while is macros. With `.` you can redo the last
command, but if you want to redo the last several commands together, that would be a
macro.

### Other

Also, with vim if you want to open a file and jump to a specific line:
```sh
vim path/to/example.omg +123
```
Will open example.omg and your cursor will be on line 123


## My Vim Config

Let's walk through my vimrc and explain what they do.
And you can ask any questions about what you see.
