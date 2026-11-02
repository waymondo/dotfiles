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
autoload -Uz compinit && compinit

eval "$(~/.local/bin/mise activate zsh)"
eval "$(fzf --zsh)"
eval "$(zoxide init zsh)"
eval "$(starship init zsh)"

fzp() {
  local root hist sel list
  local -a files
  list=$'{ [ -f "$FZP_HIST" ] && tail -r "$FZP_HIST" | while IFS= read -r p; do [ -e "$p" ] && echo "$p"; done; rg --files --hidden "$@"; } | awk \'!seen[$0]++\''
  list="sh -c ${(qq)list} sh"
  root=$(git rev-parse --show-toplevel 2>/dev/null) || root=$PWD
  hist=${XDG_STATE_HOME:-$HOME/.local/state}/fzp/${root//\//%}
  mkdir -p ${hist:h}
  sel=$(cd $root && FZP_HIST=$hist FZP_LIST=$list FZF_DEFAULT_COMMAND=$list fzf --multi \
    --preview 'bat --color=always --style=numbers --line-range=:300 {}' \
    --bind 'ctrl-s:transform:[[ $FZF_GHOST == *ignored* ]] && echo "change-ghost()+reload($FZP_LIST)" || echo "change-ghost(ignored files shown)+reload($FZP_LIST --no-ignore)"' \
    "$@") || return
  [[ -n $sel ]] || return
  files=(${(f)sel})
  print -rl -- $files >> $hist
  tail -n 500 $hist > $hist.tmp && mv $hist.tmp $hist
  ${=EDITOR} "${files[@]/#/$root/}"
}
