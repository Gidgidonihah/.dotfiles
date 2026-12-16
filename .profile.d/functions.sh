function ,colortail() {
    tail $@ | bat --paging=never -l log --style=numbers
}

function gitick(){
    # Ignoring db/ because it's often filled with loads of db data and often useless
    hr; git ick "$@" -- ':(exclude)db/' | sed -e "s/\(^[a-zA-Z].*\)/`echo -e '\033[1;34m'`\1`echo -e '\033[0m'`/" | $PAGER
}
alias gg='noglob gitick' # Overwrite a possible default alias for gg from the oh-my-zsh git plugin
alias ,gg=gg
function gi(){
    git ack "$@" | sed -e "s/\(^[a-zA-Z].*\)/`echo -e '\033[1;34m'`\1`echo -e '\033[0m'`/" | $PAGER
}
alias ,gi=gi
function vig(){
    noglob nvim `noglob git grep -Iil "$@" | tr "\n" " "`
}
alias ,vig=vig

function page(){
    cat $@ | $PAGER
}
alias ,page=page

function ssh-id-copy(){
    SERVER=$1;
    cat ~/.ssh/id_rsa.pub | ssh $SERVER 'cat >> ~/.ssh/authorized_keys'
}
alias ,ssh-id-copy=ssh-id-copy

shrug(){
    echo -n "¯\_(ツ)_/¯" | (pbcopy||xsel);
    echo "¯\_(ツ)_/¯ copied to your clipboard";
}
alias ,shrug=shrug
rainymood() {
    URL="https://media.rainymood.com/0.m4a"
    mpv "$URL" && rainymood
}
alias ,rainymood=rainymood
ztheme(){
    export ZSH_THEME="$@" && source $ZSH/oh-my-zsh.sh
}

function ,grip {
    setopt localoptions extendedglob
    local -a args=( "${@%%[[:punct:]]##}" )
    echo "Opening $args with grip and sending to the background..."
    grip -b "${args[@]}" &> /dev/null &
}

# Claude functions
ccm() { # Claude Commit Message
    claude --model sonnet --permission-mode auto "/commit-message"
}
alias ,ccm=ccm
alias ,gcm=ccm

cac() { # Claude Acceptance Criteria
    claude --model sonnet --permission-mode auto "/acceptance-criteria"
}
alias ,cac=cac
alias ,gac=cac

csr() { # Claude Self Review
    claude "/self-review"
}
alias ,csr=csr
alias ,gsr=csr

claudereview() { # Claude PR Review
    local pr="$1"
    local model="${2:-}"
    gh pr checkout "$pr" || return
    if [ -n "$model" ]; then
        claude --permission-mode auto --model "$model" "/code-review $pr"
    else
        claude --permission-mode auto "/code-review $pr"
    fi
    git checkout origin/main
}
alias ,review=claudereview
alias ,cr=claudereview

claudereview_opus() { claudereview "$1" opus; }
claudereview_sonnet() { claudereview "$1" sonnet; }
alias ,cro=claudereview_opus
alias ,crs=claudereview_sonnet

followupreview() {
    local pr="$1"
    local model="${2:-}"
    gh pr checkout "$pr" || return
    if [ -n "$model" ]; then
        claude --permission-mode auto --model "$model" "/followup-review $pr"
    else
        claude --permission-mode auto "/followup-review $pr"
    fi
    git checkout origin/main
}
alias ,fur=followupreview

autoprreview() { # PR number, then optional --dry-run
    gum spin --show-output --align right --title "Reviewing $*" -- \
        claude -p --permission-mode auto --permission-prompts none --verbose "/automated-pr-review $*"
}
alias ,apr=autoprreview

# cd into a fresh private temp directory, or a named subdirectory of one: `tempe foo`
function tempe() {
    cd "$(mktemp -d)" && chmod 700 . || return
    if [ -n "$1" ]; then
        mkdir -p "$1" && cd "$1"
    fi
}

# Play a happy or sad sound for how the previous command exited: `make test; boop`
function boop() {
    local s=$?
    if [ $s -eq 0 ]; then
        (afplay /System/Library/Sounds/Glass.aiff &)
    else
        (afplay /System/Library/Sounds/Basso.aiff &)
    fi
    return $s
}
