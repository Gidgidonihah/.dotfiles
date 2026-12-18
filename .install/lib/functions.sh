#!/bin/bash

# Pass -y to the installer to accept every prompt's default
if [[ " $* " == *" -y "* ]]; then
  ACCEPT_DEFAULTS=1
fi

# One color scheme for every gum command: pink (212) highlights, purple (99) headings
export GUM_CONFIRM_PROMPT_FOREGROUND=99
export GUM_CHOOSE_HEADER_FOREGROUND=99
export GUM_INPUT_HEADER_FOREGROUND=99
export GUM_INPUT_PROMPT_FOREGROUND=212
export GUM_SPIN_SPINNER=dot
export GUM_SPIN_SPINNER_FOREGROUND=212

banner() {
  gum style --border double --border-foreground 212 --foreground 212 --bold \
    --align center --width 50 --margin "1 0" --padding "1 2" "$@"
}

# Header for one step of the install: step <number> <total> <title>
step() {
  printf '\033]0;[%s/%s] %s\007' "$1" "$2" "$3" # terminal tab title
  echo
  gum style --foreground 99 --bold --border rounded --border-foreground 99 --padding "0 1" "[$1/$2] $3"
}

info() { gum log --time kitchen --level info "$*"; }
warn() { gum log --time kitchen --level warn "$*"; }
error() { gum log --time kitchen --level error "$*"; }

# Yes/no question that defaults to no. -y answers no.
confirm() {
  local msg="${1:-Are you sure?}"
  if [[ $ACCEPT_DEFAULTS ]]; then
    info "$msg No"
    return 1
  fi
  section
  echo >&2
  gum confirm --default=false "$msg"
}

# Show instructions (markdown) for something done by hand, and wait until it's done
manual_step() {
  section
  echo
  gum format -- "$1"
  [[ $ACCEPT_DEFAULTS ]] && return 0
  local rc
  while true; do
    gum confirm --default=false --affirmative "Done" --negative "Not yet" "${2:-Done?}"
    rc=$?
    [[ $rc == 0 ]] && return 0
    [[ $rc == 130 ]] && exit 130 # ctrl-c
  done
}

# Text input: ask <question> [default]. -y takes the default.
ask() {
  if [[ $ACCEPT_DEFAULTS ]]; then
    echo "$2"
    return 0
  fi
  section
  echo >&2
  gum input --header "$1" --value "$2" --placeholder "${2:-Type here}"
}

# Run a command under a spinner, showing its output only if it fails: spin <title> <command...>
# A failure is logged by title for main.sh's summary.
spin() {
  local title=$1; shift
  gum spin --show-error --title "$title" -- "$@" && { info "$title Done ✅ "; return; }
  local rc=$?
  error "$title failed"
  echo "$title: $*" >> "${FAILURES_LOG:-/dev/null}"
  return $rc
}

# Preferences path of a sandboxed app, for defaults: container_prefs <bundle id>
# macOS creates the container on the app's first launch, so open it once if needed.
# Then quit it, since it writes its own settings back when it quits.
container_prefs() {
  local dir=~/Library/Containers/$1/Data/Library/Preferences
  if [ ! -d "$dir" ]; then
    open -g -j -b "$1" 2> /dev/null || return 1 # not installed
    for _ in $(seq 30); do [ -d "$dir" ] && break; sleep 1; done
  fi
  osascript -e "quit app id \"$1\"" > /dev/null 2>&1 || true
  echo "$dir/$1"
}

# Spinner over a block of commands: section <title> starts one, and the next section
# call (with or without a title) ends it with a done line. Prompts end it first.
# The spinner waits on a flag file rather than being killed: gum ignores a signal that
# arrives while it starts up, which hung the install on an empty section.
section() {
  if [[ $SECTION_PID ]]; then
    rm -f "$SECTION_FLAG"
    wait "$SECTION_PID" || true
    info "$SECTION Done ✅ "
    SECTION_PID=
  fi
  [[ $1 ]] || return 0
  SECTION=$1
  SECTION_FLAG=$(mktemp)
  gum spin --title "$1" -- bash -c 'while [ -e "$1" ]; do sleep 0.1; done' _ "$SECTION_FLAG" &
  SECTION_PID=$!
}
