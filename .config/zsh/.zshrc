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

_title_preexec() {
  { sleep 0.01; print -rn -- $'\e]2;'"${1%% *} - ${PWD:t}"$'\a' } &!
  _title_job=$!
}
_title_precmd() {
  [[ -n $_title_job ]] && { kill $_title_job 2>/dev/null; unset _title_job }
  print -rn -- $'\e]2;'"❯ - ${PWD:t}"$'\a'
}
autoload -Uz add-zsh-hook
add-zsh-hook preexec _title_preexec
add-zsh-hook precmd _title_precmd
