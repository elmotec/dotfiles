# Aliases

# No real need to use python 2
alias py=python3
alias apt='sudo apt'
alias bell='echo -e "\a"'
alias ..='cd ..'
alias ...='cd ../..'
alias grep='grep --color=auto'
alias cz='python3 -m commitizen'
alias reset-time='sudo hwclock --hctosys'
alias update-apt='sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y && sudo apt autoclean -y'

# Alias for ls
alias ll='ls --color=auto -Fltrah'
alias ls='ls --color=none'

# Better find
if command -v fdfind >/dev/null 2>&1; then
    alias fd='fdfind'
fi

# Alias for docker
alias d='docker'
alias dc='docker compose'

# Alias for common commands
alias cm='chezmoi'
alias h='history'
alias j='jobs -l'
alias k=true
alias p='ps -ef'
alias r='fc -s'

if command -v nvim >/dev/null 2>&1; then
  alias vim='nvim'
fi

# Find files by name and open the selection in Neovim. Usage: ff [query] [directory]
ff() {
  rg --files --null -- "${2:-.}" |
    fzf --read0 --query "${1:-}" --bind 'enter:become(nvim -- {})' \
      --preview 'theme=${RFV_PREVIEW_THEME:-base16}
      if command -v bat >/dev/null; then
        bat --theme="$theme" --color=always --style=numbers -- {}
      elif command -v batcat >/dev/null; then
        batcat --theme="$theme" --color=always --style=numbers -- {}
      else
        cat -n -- {}
      fi' \
      --preview-window 'right,60%'
}

# Search file contents and open the selected match in Vim or Neovim.
rfv() {
  __rfv '' "$@"
}

__rfv() {
  local editor=nvim
  local search="${1}rg --with-filename --column --line-number --no-heading --color=always --smart-case -e {q} -- || true"
  shift
  fzf --ansi --disabled --query "$*" --delimiter ':' \
    --bind "start:reload:$search" \
    --bind "change:reload:$search" \
    --bind "enter:become($editor +{2} -- {1})" \
    --preview 'theme=${RFV_PREVIEW_THEME:-base16}
    if command -v bat >/dev/null; then
      bat --theme="$theme" --color=always --style=numbers --highlight-line {2} -- {1}
    elif command -v batcat >/dev/null; then
      batcat --theme="$theme" --color=always --style=numbers --highlight-line {2} -- {1}
    else
      cat -n -- {1}
    fi' \
    --preview-window 'right,60%,+{2}-/2' </dev/null
}

# Alias for git
alias g='git'
alias gac='git add . && git commit'
alias gca='git commit --amend'
alias gp='git push'

# Review changed files. Put pathspecs after --, as in gd --staged -- src/.
gd() (
  set -o pipefail
  local -a diff_args=()
  local revision_args=''
  while (( $# )) && [[ $1 != -- ]]; do
    diff_args+=("$1")
    shift
  done
  if (( $# )); then
    shift
  fi
  if (( ${#diff_args[@]} )); then
    printf -v revision_args ' %q' "${diff_args[@]}"
  fi

  git rev-parse --show-toplevel >/dev/null || return
  git diff "${diff_args[@]}" --relative --no-renames --name-only -z -- "$@" |
    fzf --read0 --with-shell 'bash -c' \
      --header 'Enter: open in Neovim | Esc: quit' \
      --preview "git --no-pager --literal-pathspecs diff$revision_args --relative --no-renames --color=always -- {}" \
      --preview-window 'right,65%' \
      --bind "enter:execute:git --literal-pathspecs difftool --no-prompt --tool=nvimdiff$revision_args --relative --no-renames -- {}"
)

unalias gg 2>/dev/null || true
gg() {
  git rev-parse --show-toplevel >/dev/null || return
  __rfv 'git ls-files -z | xargs -0 -r ' "$@"
}
# look for modified file compared to argument and send to nvim
ggm() {
  nvim -q <(git diff -U0 --relative --no-color --no-ext-diff "$@" |
    awk '/^\+\+\+ /{f=($2=="/dev/null")?"":substr($2,3)}
         /^@@/ && f!=""{split($3,a,/[+,]/); print f":"(a[2]?a[2]:1)":1: "$0}')
}

# Copy/Paste in wsl
if [[ -n "${WSL_DISTRO_NAME:-}" ]]; then
  alias pbcopy='clip.exe'
  alias pbpaste='powershell.exe Get-Clipboard'
fi

# Set title of terminal
# getting /root/.config/bashrc.d/aliases.bashrc: line 46: `set-title': not a valid identifier on spaces
function __settitle() {
    echo -ne "\033]0;$@\007";
}
alias title=__settitle

return 0
