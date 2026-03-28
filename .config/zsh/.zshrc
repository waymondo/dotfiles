zstyle ':completion:*:*:*:*:*' menu select

bindkey -e

PROMPT="%F{yellow}%~%f %F{yellow}%#%f "
HISTSIZE=1000000
SAVEHIST=1000000

setopt extended_history
setopt hist_ignore_all_dups
setopt hist_ignore_space
setopt hist_reduce_blanks
setopt inc_append_history
setopt share_history

autoload colors && colors
autoload -Uz compinit && compinit

eval "$(fzf --zsh)"
eval "$(zoxide init zsh)"
eval "$(direnv hook zsh)"
eval "$(mise activate zsh)"

gpgconf --launch gpg-agent

[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
