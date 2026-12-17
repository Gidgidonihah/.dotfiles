# Install one-off and manual things


# Install github tokens
request_github_token() {
  TYPE=$1
  SCOPE=${2:-'none'}

  info "Create a GitHub token for $TYPE (required scopes: $SCOPE)"
  confirm "Open GitHub's token page?" && open https://github.com/settings/tokens

  TOKEN=$(gum input --password --header "GitHub token for $TYPE")

  TOKEN_NAME="$(echo $TYPE | awk '{print toupper($0)}')_GITHUB_API_TOKEN"

  echo "export $TOKEN_NAME=$TOKEN" >> ~/.profile.d/private.github-tokens.sh
}
confirm "Would you like to set up a homebrew github token?" && request_github_token 'Homebrew'

# Install fonts
mkdir -p ~/Library/Fonts
FONT_DIR="${HOME}/Library/Mobile Documents/com~apple~CloudDocs/Fonts"
[ -d "$FONT_DIR" ] && find "$FONT_DIR" -name "*.icloud" | tr \\n \\0 | xargs -0 brctl download
for FONT in \
  powerline/fonts/master/NotoMono/Noto%20Mono%20for%20Powerline.ttf \
  romkatv/powerlevel10k-media/master/MesloLGS%20NF%20Regular.ttf \
  romkatv/powerlevel10k-media/master/MesloLGS%20NF%20Bold.ttf \
  romkatv/powerlevel10k-media/master/MesloLGS%20NF%20Italic.ttf \
  romkatv/powerlevel10k-media/master/MesloLGS%20NF%20Bold%20Italic.ttf
do
  NAME=${FONT##*/}
  NAME=${NAME//%20/ }
  spin "Downloading $NAME" curl -fsSL "https://raw.githubusercontent.com/$FONT" -o ~/Library/Fonts/"$NAME"
done

# Wait (up to 2 minutes) for iCloud to replace the .icloud placeholders with the fonts
if [ -d "$FONT_DIR" ]; then
  spin "Waiting for iCloud to download the fonts" bash -c 'for _ in $(seq 120); do
    [ -z "$(find "$1" -name "*.icloud" -print -quit)" ] && break
    sleep 1
  done' _ "$FONT_DIR"
  cp "$FONT_DIR"/* "${HOME}/Library/Fonts/"
else
  warn "iCloud Drive has no Fonts folder. Sign in to iCloud, then copy the fonts from it into ~/Library/Fonts"
fi

# Preview3MF: Quick Look previews for 3MF files. There's no Homebrew cask for it.
PREVIEW3MF_ZIP="${TMPDIR:-/tmp}/Preview3MF.zip"
spin "Installing Preview3MF" bash -c 'curl -fsSL "$(curl -fsSL https://api.github.com/repos/cavoco/Preview3MF/releases/latest | grep -o "https://[^\"]*\.zip" | head -1)" -o "$1" \
  && ditto -x -k "$1" /Applications' _ "$PREVIEW3MF_ZIP" \
  && open -g /Applications/Preview3MF.app
rm -f "$PREVIEW3MF_ZIP"

# Download the Vale styles named in ~/.vale.ini
command -v vale >/dev/null && (cd ~ && spin "Downloading the Vale styles" vale sync)

manual_step "Set up **Time Machine** backups."
