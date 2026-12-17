#!/bin/sh

main() {
if [ "$(uname)" = Darwin ] && ! xcode-select -p >/dev/null 2>&1; then
  echo "❌ git is required. Run: xcode-select --install" >&2
  exit 1
elif ! command -v git >/dev/null 2>&1; then
  echo "❌ git is required." >&2
  exit 1
fi

case "$0" in
  install.sh | */install.sh)
    src="$(CDPATH= cd "$(dirname "$0")" && pwd)" || exit 1
    ;;
  *)
    src="$HOME/dotfiles"
    if [ ! -d "$src/.git" ]; then
      [ -e "$src" ] && { echo "❌ $src exists and is not a git repo" >&2; exit 1; }
      echo "📦 Cloning dotfiles to $src..."
      git clone https://github.com/waymondo/dotfiles.git "$src" || exit 1
      git -C "$src" remote set-url --push origin git@github.com:waymondo/dotfiles.git
    fi
    ;;
esac
cd "$src" || exit 1

echo "🔗 Linking dotfiles..."
link() { ln -sf "$src/$1" "$HOME/$1" && echo "  linked ~/$1"; }
find .config .ssh -type f | while IFS= read -r f; do
  mkdir -p "$HOME/$(dirname "$f")"
  link "$f"
done
link .zshenv

touch ~/.hushlogin ~/.gitconfig.local ~/.zprofile.local
git config filter.pi-settings.clean 'jq "del(.lastChangelogVersion, .defaultProvider, .defaultModel, .defaultThinkingLevel, .warnings)"'

command -v mise >/dev/null 2>&1 || curl https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"

mise install -y
eval "$(mise env -s bash)"
zellij setup --install-desktop-entry

mkdir -p "$HOME/.agents/skills/hunk-review"
hunk skill show hunk-review >"$HOME/.agents/skills/hunk-review/SKILL.md"

echo "⌨️  Installing zsh completions..."
zfunc="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions"
mkdir -p "$zfunc"

for spec in bat=autocomplete/bat.zsh fd=autocomplete/_fd rg=complete/_rg \
  zoxide=completions/_zoxide hx=contrib/completion/hx.zsh; do
  cmd=${spec%%=*}
  bin=$(mise which "$cmd" 2>/dev/null) || continue
  ln -sf "$(dirname "$bin")/${spec#*=}" "$zfunc/_$cmd"
done

gitu completion zsh >"$zfunc/_gitu" || rm -f "$zfunc/_gitu"
starship completions zsh >"$zfunc/_starship" || rm -f "$zfunc/_starship"
hunk completion zsh >"$zfunc/_hunk" || rm -f "$zfunc/_hunk"

if [ "$(uname)" = Darwin ]; then
  if find ~/Library/Fonts /Library/Fonts /System/Library/Fonts -iname '*fira*code*' 2>/dev/null | grep -q .; then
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
  defaults write -g com.apple.trackpad.scaling -float 1.5

  killall Dock Finder

  printf "Log out to force loading all defaults? (y/N): "
  read -r confirm </dev/tty
  if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
    osascript -e 'tell application "System Events" to log out'
  fi
fi

echo "✅ Done"
}

main "$@"
