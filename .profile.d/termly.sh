# Work around the ruby fork problem - https://github.com/rails/rails/issues/38560
export OBJC_DISABLE_INITIALIZE_FORK_SAFETY=YES

# Aliases
alias cdt="scd ~/Sites/termly"
alias ,http="http --verify=no"
alias ,vpnprod="sudo /Users/jason/Sites/termly/sandbox/aws-vpn-client/aws-connect.sh -a prod"
alias ,vpnstag="sudo /Users/jason/Sites/termly/sandbox/aws-vpn-client/aws-connect.sh -a stag"

alias ,rspec="docker compose exec api bundle exec rspec"

# Multi repo search
alias ggt="~/.sh/multi-repo-search.sh -b ~/Sites/termly/local-platform/repos -b ~/Sites/termly/additional-repos/"

export LINTCONFIG=/Users/jason/Sites/termly/additional-repos/containers/termly/python-ci/pyproject.toml

alias tbandit="bandit -c $LINTCONFIG ./"
alias ,tbandit=tbandit
alias tpylint="pylint --rcfile=$LINTCONFIG ./"
alias ,tpylint=tpylint
alias tisort='isort --sp $LINTCONFIG --src "$PWD"'
alias ,tisort=tisort
alias tblack="black --config $LINTCONFIG"
alias ,tblack=tblack
alias tmypy="mypy --config-file $LINTCONFIG"
alias ,tmypy=tmypy
truff() {
    TARGET_VERSION=$(python -c 'import sys; print("%d%d" % sys.version_info[:2])')
    ruff check --config "$LINTCONFIG" --target-version "py$TARGET_VERSION" "$@"
}
alias ,truff=truff
alias termlintmin="echo 👓; tisort .; echo 🖤; tblack .; echo 🥷; tbandit; echo ☁️ ; tpylint;"
alias ,termlintmin=termlintmin
alias termlint="echo 🦮; truff .; echo 🕵️; tmypy .; hr; termlintmin"
alias ,termlint=termlint


function specwatch(){
  TESTS=$1
  echo "Watching tests: $TESTS"
  find \
    app/api \
    app/forms \
    app/models \
    app/interactors \
    spec/support/shared_examples \
    $TESTS \
  | entr -cc bundle exec rspec \
    $TESTS
}
alias ,specwatch=specwatch

function remote-rails-execute(){
    # Login to first aws if needed
    echo "Checking AWS login status"
    LOGIN=$(aws sts get-caller-identity &> /dev/null&&echo 'success'||echo 'fail')
    if [ $LOGIN != 'success' ]; then
        echo "Logging into AWS..."
        aws sso login --profile login;
    fi
    echo "Querying for pod"

    # Find a webserver pod
    namespace="termly"
    label="app.kubernetes.io/name=web-server,component=server"
    pod=$(kubectl get pod -n$namespace -l$label | tail -n1 | awk '{ print $1 }')
    echo "Connecting to pod: $pod"

    # Run the command
    if [[ ! -z $pod ]]; then
        if [[ ! -z $1 ]]; then
            cmd=$1
        else
            cmd="bundle exec rails c"
        fi
        kubectl exec -n $namespace -it $pod -c web-server -- /bin/bash -c "$cmd"
    else
        echo "Unable to find pod with label $label"
    fi
}
alias rrc=remote-rails-execute
alias ,rrc=remote-rails-execute
alias ,prodpod=remote-rails-execute
alias ,rrs="remote-rails-execute bash"

function docker-aws-login() {
    aws sso login --profile ecr
    aws --profile ecr ecr get-login-password | docker login -u AWS --password-stdin 104448803897.dkr.ecr.us-west-2.amazonaws.com
}
alias ,dal=docker-aws-login

function ,rubocop_branch() {
  local -a files existing
  files=("${(f)$(git changed-files | grep '.*\.rb')}")
  for f in $files; do
    [[ -f $f ]] && existing+=$f
  done
  if (( ${#existing} == 0 )); then
    echo "No changed files."
    return 0
  fi

  docker compose exec api bundle exec rubocop "${existing[@]}"
}
function ,rspec_branch() {
  local -a files existing
  files=("${(f)$(git changed-files | grep 'spec.*spec\.rb')}")
  for f in $files; do
    [[ -f $f ]] && existing+=$f
  done
  if (( ${#existing} == 0 )); then
    echo "No changed spec files."
    return 0
  fi
  docker compose exec api bundle exec rspec "${existing[@]}"
}
alias ,rcb=",rubocop_branch"
alias ,rsb=",rspec_branch"
alias ,termconsole="docker compose exec api bundle exec rails c"
alias ,termlyconsole=",termconsole"
alias ,tc=,termconsole
