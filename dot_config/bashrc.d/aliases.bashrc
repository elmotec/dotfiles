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

# Alias for git
alias g='git'
alias gac='git add . && git commit'
alias gca='git commit --amend'
alias gp='git push'
alias ggf='git ls-files | rg -n'  # look for git controlled file
alias gg='git ls-files | xargs rg -n'  # rg git controlled files
# same as gg but send the result in nvim
ggv() { nvim -q <(git ls-files | xargs rg -n --column "$@"); }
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

# Shortcut to reload .env files
reloadenv() {
  set -a
  source "${1:-.env}"
  set +a
}

return 0
