#!/bin/bash

ORIG_PATH=$(pwd)

REPOS=(
  "git@github.com:Gidgidonihah/gidgidonihah.github.com.git"
)

# Clone into ~/Sites
mkdir -p ${HOME}/Sites
cd ~/Sites
for REPO in "${REPOS[@]}"; do
  spin "Cloning ${REPO##*/}" git clone -q $REPO
done

# Return to where the script started
cd $ORIG_PATH
