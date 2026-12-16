# Alias for thefuck
eval "$(thefuck --alias f)"

# General aliases
alias please='sudo'
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
alias ls='ls -AG'
alias lh="ls -alh"
alias dc='docker compose'
alias dclogs='docker compose logs -f -n30'
alias xdg-open="open"
alias tf=terraform
alias cat="bat"
alias ff="fzf --preview 'bat --color=always --style=numbers --line-range=:500 {}'"
alias grep="grep --exclude-dir=node_modules" # I never want to grep node modules...
alias m=music
alias fd="fd -H" # Always include searching for .hidden files
alias tree="tree -I \"*pyc|__pycache__\""

# Get my current IP address
alias ip="ifconfig en0 | awk '$1 == "inet" {print $2}'" # Get your IPv4 IP address from ifconfig.
alias ipv6="ifconfig en0 | awk '$1 == "inet6" {print $2}'" # Get your IPv6 IP address from ifconfig.
alias myip='IP=$(dig +short myip.opendns.com @resolver1.opendns.com) && echo "My WAN/Public IP address: ${IP}"'
alias ,ip="ifconfig en0 | awk '$1 == "inet" {print $2}'" # Get your IPv4 IP address from ifconfig.
alias ,ipv6="ifconfig en0 | awk '$1 == "inet6" {print $2}'" # Get your IPv6 IP address from ifconfig.
alias ,myip='IP=$(dig +short myip.opendns.com @resolver1.opendns.com) && echo "My WAN/Public IP address: ${IP}"'

# get image dimensions
alias ,imgdim='sips -g pixelHeight -g pixelWidth $1'

# User specific aliases and functions
alias ping="ping -c4"
alias ,stfp="git status | fpp"

# Finder (functions from the oh-my-zsh macos plugin)
alias ,pfd=pfd # Print the front Finder window's folder
alias ,pfs=pfs # Print the files selected in Finder
alias ,cdf=cdf # cd to the front Finder window's folder
alias ,pushdf=pushdf # pushd to the front Finder window's folder
alias ,ofd=ofd # Open the current directory in Finder
alias ,ql=quick-look # Quick Look a file

alias ,copy=copy # Copy stdin to the clipboard, minus the final newline
alias ,pasta=pasta # Paste the clipboard to stdout
alias ,scratch=scratch # Open a new temp file in $EDITOR
alias ,nato=nato # Spell text in the NATO alphabet
alias ,rn=rn # Print the time, the date and this month's calendar
alias ,prettypath=prettypath # Print $PATH one entry per line
alias ,emoji=emoji # Print emoji, filtered by keyword
alias ,httpstatus=httpstatus # Describe an HTTP status code
alias ,today=today # Print today's date
alias ,now=now # Print the current time in the local time zone
alias ,utcnow=utcnow # Print the current time in UTC
alias ,tempe=tempe # cd into a fresh private temp directory
alias ,boop=boop # Play a sound for the previous command's exit status

# k8s aliases
alias k=kubectl
alias ,k=kubectl
alias kx=kubectx
alias ,kx=kubectx
alias kns=kubens
alias ,kns=kubens

# Typo aliases
# See typos.sh

# Remove some oh-my-zsh plugin aliases
unalias y 2> /dev/null

# Run command without network
alias ,nonet="sandbox-exec -f ~/no-network.sandbox"

# Multi repo search
# alias ggg="~/.sh/multi-repo-search.sh ~/Sites/"

# Facbook path picker is silly
alias fpp="fpp --non-interactive"

# Officially switching over to neovim
alias vim="nvim"
alias vi="nvim"
alias vimdiff='nvim -d'

# Open vim without a user profile
alias ,uvim="vi -u NONE"

# Give me a uuid quick and easy to my clipboard
alias ,uuid='uuidgen | tr -d "\n" | tr "[:upper:]" "[:lower:]" | pbcopy'

# Custom bin scripts
alias ,ghacconvert="~/.bin/gh-ac-convert"

# Git aliases
alias ,ghreview="gh search prs --review-requested=@me --state=open -- -reviewed-by:@me"
alias ,ghrereview="gh search prs --review-requested=@me --state=open reviewed-by:@me"
alias ,ghpr="~/.bin/github-pr-status"
