#!/bin/sh

if xcode-select -p >/dev/null 2>&1; then
  echo "✅ Xcode Command Line Tools already installed."
else
  echo "🔧 Xcode Command Line Tools not found. Installing..."
  xcode-select --install
  echo "⏳ Waiting for Xcode Command Line Tools installation to complete..."
  while ! xcode-select -p >/dev/null 2>&1; do
    sleep 1
  done
fi

command -v /opt/nanobrew/prefix/bin/nb >/dev/null 2>&1 || curl -fsSL https://nanobrew.trilok.ai/install | bash
export PATH="/opt/nanobrew/prefix/bin:$PATH"
nb install --cask ghostty
nb install --cask zed

echo "🔗 Linking dotfiles..."
src="$(pwd)"
link() { ln -sf "$src/$1" "$HOME/$1" && echo "  linked ~/$1"; }
find .config .ssh -type f | while IFS= read -r f; do
  mkdir -p "$HOME/$(dirname "$f")"
  link "$f"
done
link .hushlogin
link .zshenv

touch ~/.gitconfig.local

command -v mise >/dev/null 2>&1 || curl https://mise.run | sh

mise install -y

defaults write -g KeyRepeat -int 2
defaults write -g ApplePressAndHoldEnabled -bool false
defaults write -g com.apple.keyboard.fnState -bool true
defaults write -g com.apple.mouse.scaling -float 4.0
defaults write -g NSAutomaticCapitalizationEnabled -bool false
defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false
defaults write com.apple.LaunchServices LSQuarantine -bool false
defaults write com.apple.desktopservices DSDontWriteNetworkStores true

read -p "Log out to force loading all defaults? (y/N): " confirm
if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
  osascript -e 'tell application "System Events" to log out'
else
  echo "✅ Done"
fi
