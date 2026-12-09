#!/bin/sh

src="$(CDPATH= cd "$(dirname "$0")/.." && pwd)" || exit 1
cd "$src" || exit 1

echo "🔗 Linking dotfiles..."
link() { ln -sf "$src/$1" "$HOME/$1" && echo "  linked ~/$1"; }
find .config .ssh -type f | while IFS= read -r f; do
  mkdir -p "$HOME/$(dirname "$f")"
  link "$f"
done
link .zshenv

find .local/bin -type f | while IFS= read -r f; do
  mkdir -p "$HOME/$(dirname "$f")"
  chmod +x "$src/$f"
  link "$f"
done

touch ~/.hushlogin ~/.gitconfig.local
git config filter.pi-settings.clean 'jq "del(.lastChangelogVersion, .defaultProvider, .defaultModel)"'

command -v mise >/dev/null 2>&1 || curl https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"

mise install -y
eval "$(mise env -s bash)"

echo "🧭 Installing Hunk review skill..."
mkdir -p "$HOME/.agents/skills/hunk-review"
hunk skill show hunk-review >"$HOME/.agents/skills/hunk-review/SKILL.md"

echo "⌨️  Installing zsh completions..."
zfunc="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions"
mkdir -p "$zfunc"

for spec in bat=autocomplete/bat.zsh fd=autocomplete/_fd rg=complete/_rg \
  zoxide=completions/_zoxide hx=contrib/completion/hx.zsh; do
  cmd=${spec%%=*}
  bin=$(mise which "$cmd" 2>/dev/null) || continue
  ln -sf "$(dirname "$bin")/${spec#*=}" "$zfunc/_$cmd" && echo "  linked _$cmd"
done

gitu completion zsh >"$zfunc/_gitu" || rm -f "$zfunc/_gitu"
starship completions zsh >"$zfunc/_starship" || rm -f "$zfunc/_starship"
hunk completion zsh >"$zfunc/_hunk" || rm -f "$zfunc/_hunk"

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
  fonturl="https://github.com/google/fonts/raw/main/ofl/firacode/FiraCode%5Bwght%5D.ttf"
  fontfile="$HOME/Library/Fonts/FiraCode.ttf"
  tmpfile="$fontfile.part"
  mkdir -p "$HOME/Library/Fonts"
  if curl -fsSL "$fonturl" -o "$tmpfile"; then
    mv "$tmpfile" "$fontfile"
    echo "  installed Fira Code to $fontfile"
  else
    rm -f "$tmpfile"
    echo "  ⚠️  could not download Fira Code from $fonturl" >&2
  fi
fi

defaults write -g AppleInterfaceStyleSwitchesAutomatically -bool true
defaults write -g AppleICUForce24HourTime -bool true
defaults write -g KeyRepeat -int 2
defaults write -g ApplePressAndHoldEnabled -bool false
defaults write -g com.apple.keyboard.fnState -bool true
defaults write com.apple.HIToolbox AppleFnUsageType -int 0
defaults write -g com.apple.mouse.scaling -float 4.0
defaults write -g NSAutomaticCapitalizationEnabled -bool false
defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false
defaults write com.apple.LaunchServices LSQuarantine -bool false
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true
defaults write com.apple.dock autohide -bool true
defaults write com.apple.WindowManager StandardHideWidgets -bool true
defaults write com.apple.WindowManager StageManagerHideWidgets -bool true
defaults write -g AppleKeyboardUIMode -int 2
defaults write -g NSNavPanelExpandedStateForSaveMode -bool true
defaults write com.apple.finder FXPreferredViewStyle -string "clmv"

killall Dock Finder
printf "Log out to force loading all defaults? (y/N): "
read -r confirm
if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
  osascript -e 'tell application "System Events" to log out'
else
  echo "✅ Done"
fi
