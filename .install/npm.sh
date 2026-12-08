#!/bin/bash

# NPM Global Installs
echo "🥤   Installing global npm packages"

NPM_PKGS=(
    "@microsoft/inshellisense"
    "caniuse-cli"
    "eslint-cli"
    "gistup"
    "http-server"
    "import-js"
    "localtunnel"
    "markdown-toc"
    "npms-cli"
    # "write-good" It seems to be more annoying than anything. Especially in docs.
)

multi_select_from_list "${NPM_PKGS[@]}"

echo "🥤   Installing: ${selected_packages[@]}"
npm install -g ${selected_packages[@]}
