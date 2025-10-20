eval "$(/opt/homebrew/bin/brew shellenv)"

export VISUAL="zed --wait"
export EDITOR=$VISUAL
export GPG_TTY=$(tty)
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"
export HOMEBREW_NO_AUTO_UPDATE=1
export CLICOLOR=1
