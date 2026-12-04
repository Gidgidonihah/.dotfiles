# Set the iterm title to my current directory (dirname)
## Set iTerm Tab Title to Current Working Directory
DISABLE_AUTO_TITLE="true"

iterm_tab_title() {
  local dir="${PWD##*/}"
  local branch
  branch=$(git symbolic-ref --short HEAD 2>/dev/null)
  if [[ -n "$branch" ]]; then
    echo -ne "\e]0;${dir} : ${branch}\a"
  else
    echo -ne "\e]0;${dir}\a"
  fi
}
add-zsh-hook precmd iterm_tab_title
