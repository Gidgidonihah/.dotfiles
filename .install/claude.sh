#!/bin/bash

# Configure Claude Code (installed by brew.sh)
if ! command -v claude > /dev/null; then
  warn "Claude Code isn't installed, so skipping its setup"
  return
fi

[ -d /Applications/Claude.app ] && open -a Claude
gum format -- "Sign in to the **Claude** app, and to **Claude Code** here. Then type \`/exit\` to come back."
claude || true # exits non-zero after /exit

# The dotfiles' .gitconfig rewrites GitHub https URLs to SSH. Ignore it, so the
# public marketplaces and plugins clone without an SSH key on GitHub.
export GIT_CONFIG_GLOBAL=/dev/null

spin "Adding the official plugin marketplace" claude plugin marketplace add anthropics/claude-plugins-official
spin "Adding the ponytail marketplace" claude plugin marketplace add DietrichGebert/ponytail
# My own plugins. The repo is private, so this needs the SSH key from ssh.sh
spin "Adding my plugin marketplace" claude plugin marketplace add git@github.com:Gidgidonihah/ai-plugin-marketplace.git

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
  spin "Installing $PLUGIN" claude plugin install "$PLUGIN"
done

spin "Adding the Sentry MCP server" claude mcp add --scope user --transport http sentry https://mcp.sentry.dev/mcp

unset GIT_CONFIG_GLOBAL
