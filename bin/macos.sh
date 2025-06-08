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

echo "🔧 Setting up asdf"
while IFS= read -r line; do
  [[ -z "$line" ]] && continue

  plugin=$(echo "$line" | awk '{print $1}')

  echo "Adding plugin: $plugin"
  asdf plugin add "$plugin"

  echo "Installing: $line"
  asdf install $line
done < "$HOME/.tool-versions"

echo "🔧 Writing defaults"

# key repeat
defaults write -g InitialKeyRepeat -int 15
defaults write -g KeyRepeat -int 2
defaults write NSGlobalDomain com.apple.keyboard.fnState -bool true

# mouse
defaults write NSGlobalDomain com.apple.mouse.scaling -float "0.5"

# plain text edit
defaults write com.apple.TextEdit "RichText" -bool "false"

# hide the dock
defaults write com.apple.dock "autohide" -bool "true"

# menu bar clock
defaults write com.apple.menuextra.clock "DateFormat" -string "\"EEE d MMM HH:mm\""

# safari
# defaults write com.apple.Safari IncludeInternalDebugMenu -bool true
# defaults write com.apple.Safari IncludeDevelopMenu -bool true
# defaults write com.apple.Safari WebKitDeveloperExtrasEnabledPreferenceKey -bool true
# defaults write com.apple.Safari "ShowFullURLInSmartSearchField" -bool "true"

defaults write NSGlobalDomain WebKitDeveloperExtras -bool true

defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false

read -p "Log out to force loading all defaults? (y/N): " confirm
if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
  osascript -e 'tell application "System Events" to log out'
else
  echo "✅ Done"
fi
