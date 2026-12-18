#!/bin/bash
# Brew Install packages

# Packages were already picked from the checklist, so don't confirm each install
export HOMEBREW_NO_ASK=1

# Required packages
REQUIRED_PKGS=(
    "cmake" # Cross-platform make
    "dockutil" # Manage Dock items from the command line (macOS.sh sets the Dock)
    "git-delta" # A fancy diff viewer for git
    "gnupg" # GNU Pretty Good Privacy (PGP) package
    "mas" # Mac App Store command-line interface
    "node" # JS Engine
    "pinentry-mac" # Pinentry for GPG on Mac
    "python" # Python programming language
    "virtualenvwrapper" # Required because it's part of shell startup
)
info "Installing the required packages"
brew install ${REQUIRED_PKGS[@]}

BREW_PKGS=(
    "awscli # Official Amazon AWS command-line interface"
    "bat # A better cat"
    "colordiff # Color-highlighted diff(1) output"
    "universal-ctags # Generate tags found in source files"
    "entr # Run arbitrary commands when files change"
    "fd # Simple, fast and user-friendly alternative to find"
    "fpp # Facebook Path Picker"
    "fx # Terminal JSON viewer"
    "fzf # Command-line fuzzy finder"
    "gh # GitHub CLI"
    "glow # CLI Markdown formatter"
    "git # ... git"
    "git-secrets # Prevents you from committing sensitive information to a git repo"
    "git-extras # Extra git commands"
    "go # The Go programming language"
    "gping # Ping, but with a graph"
    "grip # Github-flavored markdown previewer"
    "gron # Make JSON greppable"
    "hadolint # Dockerfile linter"
    "harper # Grammar checker, linted through ALE"
    "helm # K8s Package Manager"
    "howdoi # CLI quick answer (see also TLDR)"
    "hr # <hr />, for your terminal window"
    "httpie # User-friendly cURL replacement"
    "iredis # Redis CLI replacement"
    "jq # Command-line JSON processor"
    "jsonlint # JSON validator"
    "k9s # Terminal UI for Kubernetes"
    "kubectx # Switch between kubectl contexts easily"
    "kubernetes-cli # ... k8s CLI"
    "litecli # SQLite CLI"
    "markdownlint-cli # CLI for a markdown linter"
    "mycli # MySQL CLI"
    "nvim # Neovim"
    "nvm # Node Version Manager"
    "oha # HTTP load generator, inspired by rakyll/hey"
    "pgcli # Postgres CLI"
    "pv # Monitor data's progress through a pipe"
    "pyenv # Python version manager"
    "python-yq # Command-line YAML and XML processor that wraps jq"
    "ripgrep # Search tool like grep and The Silver Searcher"
    "sops # Simple and flexible tool for managing secrets"
    "spacer # Small command-line utility for adding spacers to command output"
    "tailspin # Log colorizer"
    "terminal-notifier # Send macOS User Notifications from the command-line"
    "thefuck # Programmatically correct mistyped console commands"
    "tidy-html5 # Granddaddy of HTML tools, with support for modern standards"
    "tlrc # tldr: simplified and community-driven man pages"
    "tree # Display directories as trees"
    "vale # Prose linter, through ALE. Rules live in ~/.vale.ini"
    "watch # Executes a program periodically, showing output fullscreen"
    "wget # Internet File Retriever"
    "yamllint # YAML linter"
    "yap # CLI transcription tool"
    "yarn # JS package manager"

    # Casks
    "homebrew/cask/1password # Password manager"
    "homebrew/cask/bambu-studio # Slicer for Bambu Lab 3D printers"
    "homebrew/cask/chatgpt # OpenAI's desktop app"
    "homebrew/cask/claude # Anthropic's desktop app"
    "homebrew/cask/claude-code # Anthropic's terminal app"
    "homebrew/cask/iterm2 # A better MacOS Terminal"
    "homebrew/cask/orbstack # Docker containers and Linux VMs (replaces Docker Desktop)"
    "homebrew/cask/privadovpn # VPN"
    "homebrew/cask/slack # Team chat"
    "homebrew/cask/tailscale-app # Private network between my devices"
    "homebrew/cask/sequel-ace # MySQL/MariaDB database management platform (Sequel Pro's successor)"
    "homebrew/cask/vimr # GUI for the Neovim text editor"
    "homebrew/cask/slite # Team communication and collaboration software"
    "homebrew/cask/fellow # Collaborative meeting agendas, notes, and action items"
    "homebrew/cask/notion-calendar # Calendar for professionals and teams"
    ## Browsers
    "homebrew/cask/google-chrome"
        # "homebrew/cask/firefox"
        # "homebrew/cask/brave-browser"
        # "homebrew/cask/safari-technology-preview"
        # "homebrew/cask/google-chrome@canary"

    # Custom taps
    "keith/formulae/reminders-cli # A CLI tool for working with Apple Reminders"

    # Previously used but no longer requested on install. These are here for reference
    # as I sometimes want to go remember what they were and install them. "What did I
    # used to install by default?" I hear you saying "Why not just look at commit
    # history, that's where that belongs?" And sure, I could parse all the git commits
    # to find what's been in there. But this is not history, this is notes. Things I
    # want to be able to easily reference. So I leave them here. Deal with it.
    # "hey" # Replaced by oha
    # "jid" # Json Incremental Digger
    # "joplin-cli" # Markdown note manager. I just use osx notes now.
    # "lynx" # I very rarely use a CLI browser these days
    # "ngrok" # Replaced with localtunnel via npm. But I use both.
    # "nodeenv" # Not installed by default
    # "pre-commit" # Useful reference to precommit config tooling
    # "svgo" # Nodejs-based tool for optimizing SVG vector graphics files
    # "wireguard-go" # Fast, Madern VPN Tunnel (in go)
    # "yadm" Yet Another Dotfiles Manager. Should I use this?
    # "homebrew/cask/imagealpha" # Front-end tooling
    # "homebrew/cask/imageoptim" # Front-end tooling
    # "homebrew/cask/arc"
    # "homebrew/cask/devutils"
    # "homebrew/cask/firefox"
    # "homebrew/cask/zoom"
    # "homebrew/cask/muzzle" # Feature is built in to OSX now.
    # "homebrew/cask/macdown" # Abandonware. Requires rosetta.
)

# Apps that need a license or sign-in after installing
LICENSED_PKGS=(
    "homebrew/cask/choosy # Pick a browser for each link"
    "homebrew/cask/moom # Window manager"
    # "homebrew/cask/rocket # Emoji picker. Replaced by EmojiFinder (mas.sh)"
    # "homebrew/cask/bartender # Menu bar organizer. Purchased, but not using it right now"
)

multi_select_from_list "Homebrew packages" "${BREW_PKGS[@]}" "${LICENSED_PKGS[@]}"

info "Installing ${#selected_packages[@]} packages"
# Moom 4.2 is the last licensed version, and the cask only has the latest
INSTALL=()
for PKG in "${selected_packages[@]}"; do
    [[ $PKG == homebrew/cask/moom ]] || INSTALL+=("$PKG")
done
if [[ ${#INSTALL[@]} -lt ${#selected_packages[@]} ]]; then
    spin "Installing Moom 4.2" bash -c '
        curl -fsSL -o "$TMPDIR/moom.dmg" https://manytricks.com/download/_do_not_hotlink_/moom420.dmg &&
        MOUNT=$(hdiutil attach -nobrowse -readonly "$TMPDIR/moom.dmg" 2> /dev/null | awk -F"\t" "/\/Volumes\//{print \$NF}") &&
        cp -R "$MOUNT/Moom.app" /Applications/ && hdiutil detach -quiet "$MOUNT"'
fi

# One unknown name fails the whole install, so retry the missing ones one at a time
[[ ${#INSTALL[@]} -gt 0 ]] && { brew install "${INSTALL[@]}" || for PKG in "${INSTALL[@]}"; do brew list "${PKG##*/}" &> /dev/null || brew install "$PKG"; done; }

if [[ " ${selected_packages[*]} " =~ "1password " ]]; then
    open /Applications/1Password.app
    manual_step "Sign in to **1Password** and install its browser extensions."
fi

LICENSED=()
for PKG in "${LICENSED_PKGS[@]%% *}"; do
    NAME=${PKG##*/}
    [[ " ${selected_packages[*]} " == *" $PKG "* ]] && LICENSED+=("**$(tr a-z A-Z <<< "${NAME:0:1}")${NAME:1}**")
done
# Choosy and Moom
case ${#LICENSED[@]} in
    0) ;;
    1) manual_step "Enter your license for ${LICENSED[0]}." ;;
    2) manual_step "Enter your licenses for ${LICENSED[0]} and ${LICENSED[1]}." ;;
    *) LIST=$(printf '%s, ' "${LICENSED[@]:0:${#LICENSED[@]}-1}")
       manual_step "Enter your licenses for ${LIST}and ${LICENSED[${#LICENSED[@]}-1]}." ;;
esac
