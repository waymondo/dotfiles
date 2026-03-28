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

if [ -x /opt/homebrew/bin/brew ]; then
  echo "✅ Homebrew is already installed."
else
  echo "🍺 Homebrew not found. Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  echo "✅ Homebrew installation complete."
fi

eval "$(/opt/homebrew/bin/brew shellenv)"
HOMEBREW_NO_AUTO_UPDATE=1 brew bundle --file=.config/homebrew/Brewfile

stow -t ~/ .

touch ~/.gitconfig.local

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
