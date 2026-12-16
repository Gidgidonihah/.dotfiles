#!/bin/bash

# Configure Claude Code (installed by brew.sh)
echo "🤖   Configuring Claude Code"

enter_to_continue "Please run claude and sign in, then exit it"
confirm_to_continue "Have you signed in to Claude Code?"

# The dotfiles' .gitconfig rewrites GitHub https URLs to SSH. Ignore it, so the
# public marketplaces and plugins clone without an SSH key on GitHub.
export GIT_CONFIG_GLOBAL=/dev/null

claude plugin marketplace add anthropics/claude-plugins-official
claude plugin marketplace add DietrichGebert/ponytail
# My own plugins. The repo is private, so this needs the SSH key from ssh.sh
claude plugin marketplace add git@github.com:Gidgidonihah/ai-plugin-marketplace.git

for PLUGIN in \
  ponytail@ponytail \
  datadog@claude-plugins-official \
  pyright-lsp@claude-plugins-official \
  ruby-lsp@claude-plugins-official \
  acceptance-criteria@gidgidonihah \
  automated-pr-review@gidgidonihah \
  commit-message@gidgidonihah \
  followup-review@gidgidonihah \
  jason-review@gidgidonihah \
  pr-reviewers@gidgidonihah \
  thorough-review@gidgidonihah \
  ticket-planner@gidgidonihah \
  writing-style@gidgidonihah
do
  claude plugin install "$PLUGIN"
done

claude mcp add --scope user --transport http sentry https://mcp.sentry.dev/mcp

unset GIT_CONFIG_GLOBAL
