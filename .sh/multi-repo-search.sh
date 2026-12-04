#!/usr/bin/env bash

# TODO: hide repos that had no results

CMD=$EDITOR
BASES=()
while getopts "pb:" OPTION; do
    case $OPTION in
      p) CMD=$PAGER ;;
      b) BASES+=("$OPTARG") ;;
      :) echo "ERROR: '-$OPTARG' requires an argument"
         exit 1 ;;
      *) echo "ERROR: '-$OPTARG' is not a valid option"
         exit 1 ;;
    esac
done

# Default to ~/Sites if no -b was given
if [ ${#BASES[@]} -eq 0 ]; then
    BASES=(~/Sites)
fi

# Use hr if available, but fallback
if ! [ -x "$(command -v hr)" ]; then
  function hr() {
    echo '-------------------'
  }
fi

DIRS=()
for base in "${BASES[@]}"; do
    while IFS= read -r d; do
        DIRS+=("$d")
    done < <(find "$base" -maxdepth 1 -type d)
    while IFS= read -r d; do
        DIRS+=("$d")
    done < <(find "$base" -maxdepth 1 -type l)
done

SEARCHTERM=${@:$OPTIND}
TMPFILE="/tmp/searchfile.$(date +%Y%m%d%H%M%S).txt"

if [ "$SEARCHTERM" == "" ]; then
    echo 'Please provide a search term.'
    exit 1
fi

hr >> "$TMPFILE"
echo "Searching all repos for \"$SEARCHTERM\"" | tee -a "$TMPFILE"
hr >> "$TMPFILE"
echo '' >> "$TMPFILE"

for repo in "${DIRS[@]}"; do
    if [ -e "$repo/.git" ]; then
        hr _ >> "$TMPFILE"
        echo "Searching $repo" | tee -a "$TMPFILE"
        echo '------' >> "$TMPFILE"
        echo '' >> "$TMPFILE"
        cd "$repo" || continue
        git --no-pager grep --ignore-case "$SEARCHTERM" >> "$TMPFILE"
        echo '' >> "$TMPFILE"
        echo '' >> "$TMPFILE"
    fi
done

clear

TMPFILE="$TMPFILE +/$SEARCHTERM"
$CMD $TMPFILE
