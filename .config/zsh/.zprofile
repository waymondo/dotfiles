setopt auto_cd
setopt no_case_glob

autoload -Uz compinit
compinit
zstyle ':completion:*:*:*:*:*' menu select
zstyle ':completion::complete:*' use-cache yes

autoload -U colors
colors

unsetopt nomatch

setopt promptsubst

bindkey -e

HISTSIZE=1000000
SAVEHIST=1000000
HISTORY_IGNORE="(ls|cd|pwd|exit)*"
setopt extended_history
setopt hist_ignore_all_dups
setopt hist_ignore_space
setopt share_history
setopt hist_reduce_blanks

setopt autocd

eval "$(/opt/homebrew/bin/brew shellenv)"
eval "$(fzf --zsh)"

gpg-connect-agent /bye >/dev/null
