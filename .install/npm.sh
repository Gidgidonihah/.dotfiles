#!/bin/bash

# NPM Global Installs
echo "🥤   Installing global npm packages"

NPM_PKGS=(
    "caniuse-cli # Browser support tables from caniuse.com"
    "localtunnel # Public URL for a local server, like ngrok"
    "markdown-toc # Generates a table of contents for markdown files"
    # "npms-cli" # Search npm from the terminal, ranked by npms.io quality scores
    # "write-good" It seems to be more annoying than anything. Especially in docs.
)

multi_select_from_list "Global npm packages" "${NPM_PKGS[@]}"

echo "🥤   Installing: ${selected_packages[@]}"
npm install -g ${selected_packages[@]}
