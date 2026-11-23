#!/bin/sh

src="$(CDPATH= cd "$(dirname "$0")/.." && pwd)" || exit 1
cd "$src" || exit 1

echo "🔗 Linking dotfiles..."
link() { ln -sf "$src/$1" "$HOME/$1" && echo "  linked ~/$1"; }
find .config .ssh -type f | while IFS= read -r f; do
  mkdir -p "$HOME/$(dirname "$f")"
  link "$f"
done
link .hushlogin
link .zshenv

find .local/bin -type f | while IFS= read -r f; do
  mkdir -p "$HOME/$(dirname "$f")"
  chmod +x "$src/$f"
  link "$f"
done

touch ~/.gitconfig.local

command -v mise >/dev/null 2>&1 || curl https://mise.run | sh

mise install -y

echo "🔤 Installing Fira Code..."
font_installed() {
  for d in "$HOME/Library/Fonts" /Library/Fonts /System/Library/Fonts; do
    for f in "$d"/*[Ff]ira*[Cc]ode*; do
      [ -e "$f" ] && return 0
    done
  done
  return 1
}

if font_installed; then
  echo "  Fira Code already installed"
else
  fontdir=$(mktemp -d) || exit 1
  fonturl="https://github.com/google/fonts/raw/main/ofl/firacode/FiraCode%5Bwght%5D.ttf"
  fontfile="$fontdir/FiraCode[wght].ttf"
  if curl -fsSL "$fonturl" -o "$fontfile"; then
    open "$fontfile"
    echo "  downloaded to $fontfile and opened it — hit Install in Font Book"
  else
    echo "  ⚠️  could not download Fira Code from $fonturl" >&2
  fi
fi

defaults write -g KeyRepeat -int 2
defaults write -g ApplePressAndHoldEnabled -bool false
defaults write -g com.apple.keyboard.fnState -bool true
defaults write -g com.apple.mouse.scaling -float 4.0
defaults write -g NSAutomaticCapitalizationEnabled -bool false
defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false
defaults write com.apple.LaunchServices LSQuarantine -bool false
defaults write com.apple.desktopservices DSDontWriteNetworkStores true
defaults write com.apple.dock mineffect -string "scale"

read -p "Log out to force loading all defaults? (y/N): " confirm
if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
  osascript -e 'tell application "System Events" to log out'
else
  echo "✅ Done"
fi
