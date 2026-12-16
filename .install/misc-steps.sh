# Install one-off and manual things

# Install Apps from Mac App Store
echo "🥤   Executing misc steps"

# Install github tokens
request_github_token() {
  TYPE=$1
  SCOPE=${2:-'none'}

  echo "Please generate a github token for $TYPE (required scopes: $SCOPE)"
  confirm 'Open github link?' && open https://github.com/settings/tokens

  MSG="Please enter your github token for $TYPE"
  TOKEN=$(get_input 'Enter your access token')

  TOKEN_NAME="$(echo $TYPE | awk '{print toupper($0)}')_GITHUB_API_TOKEN"

  echo "export $TOKEN_NAME=$TOKEN" >> ~/.profile.d/private.github-tokens.sh
}
confirm "Would you like to set up a homebrew github token?" && request_github_token 'Homebrew'

# Install fonts
mkdir -p ~/Library/Fonts
FONT_DIR="${HOME}/Library/Mobile Documents/com~apple~CloudDocs/Fonts"
[ -d "$FONT_DIR" ] && find "$FONT_DIR" -name "*.icloud" | tr \\n \\0 | xargs -0 brctl download
curl -fL https://raw.githubusercontent.com/powerline/fonts/master/NotoMono/Noto%20Mono%20for%20Powerline.ttf -o ~/Library/Fonts/Noto\ Mono\ for\ Powerline.ttf
curl -fL https://raw.githubusercontent.com/romkatv/powerlevel10k-media/master/MesloLGS%20NF%20Regular.ttf -o ~/Library/Fonts/MesloLGS\ NF\ Regular.ttf
curl -fL https://raw.githubusercontent.com/romkatv/powerlevel10k-media/master/MesloLGS%20NF%20Bold.ttf -o ~/Library/Fonts/MesloLGS\ NF\ Bold.ttf
curl -fL https://raw.githubusercontent.com/romkatv/powerlevel10k-media/master/MesloLGS%20NF%20Italic.ttf -o ~/Library/Fonts/MesloLGS\ NF\ Italic.ttf
curl -fL https://raw.githubusercontent.com/romkatv/powerlevel10k-media/master/MesloLGS%20NF%20Bold%20Italic.ttf -o ~/Library/Fonts/MesloLGS\ NF\ Bold\ Italic.ttf

# Wait (up to 2 minutes) for iCloud to replace the .icloud placeholders with the fonts
if [ -d "$FONT_DIR" ]; then
  for _ in $(seq 120); do
    [ -z "$(find "$FONT_DIR" -name "*.icloud" -print -quit)" ] && break
    sleep 1
  done
  cp "$FONT_DIR"/* "${HOME}/Library/Fonts/"
else
  echo "${yellow}iCloud Drive has no Fonts folder. Sign in to iCloud, then copy the fonts from it into ~/Library/Fonts${reset}"
fi

# Preview3MF: Quick Look previews for 3MF files. There's no Homebrew cask for it.
PREVIEW3MF_ZIP="${TMPDIR:-/tmp}/Preview3MF.zip"
curl -fsSL "$(curl -fsSL https://api.github.com/repos/cavoco/Preview3MF/releases/latest | grep -o 'https://[^"]*\.zip' | head -1)" -o "$PREVIEW3MF_ZIP" \
  && ditto -x -k "$PREVIEW3MF_ZIP" /Applications \
  && open -g /Applications/Preview3MF.app
rm -f "$PREVIEW3MF_ZIP"

# Download the Vale styles named in ~/.vale.ini
command -v vale >/dev/null && (cd ~ && vale sync)

confirm_to_continue "Have you setup time machine backups?"
