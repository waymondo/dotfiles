zstyle ':completion:*:*:*:*:*' menu select

bindkey -e

HISTSIZE=1000000
SAVEHIST=1000000

setopt extended_history
setopt hist_ignore_all_dups
setopt hist_ignore_space
setopt hist_reduce_blanks
setopt inc_append_history
setopt share_history

autoload colors && colors
fpath=("${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions" $fpath)
autoload -Uz compinit && compinit

eval "$(~/.local/bin/mise activate zsh)"
eval "$(fzf --zsh)"
eval "$(zoxide init zsh)"
eval "$(starship init zsh)"
eval "$(wt config shell init zsh)"

fzp() {
  [[ -o zle ]] && zle -I
  command fzp "$@"
  [[ -o zle ]] && zle reset-prompt
}
zle -N fzp
bindkey '^Xp' fzp
