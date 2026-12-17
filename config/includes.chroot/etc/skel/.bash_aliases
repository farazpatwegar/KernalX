# KernelX shell defaults.
alias ll='ls -alF'
alias gs='git status -sb'
alias gl='git log --oneline --graph -15'
alias ..='cd ..'
alias ports='ss -tulpn'
HISTSIZE=20000
HISTFILESIZE=40000
shopt -s histappend autocd 2>/dev/null

# mkcd <dir>: make a directory and enter it. serve [port]: share this folder on localhost.
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }
serve() { python3 -m http.server --bind 127.0.0.1 "${1:-8000}"; }

# Prompt: path, git branch and the last command's exit code when it failed.
[ -r /usr/lib/git-core/git-sh-prompt ] && . /usr/lib/git-core/git-sh-prompt
__kx_prompt() {
  local status=$? branch='' failed=''
  declare -F __git_ps1 >/dev/null && branch="$(__git_ps1 ' %s')"
  (( status )) && failed=" \[\e[31m\]✗$status"
  PS1="\[\e[38;5;245m\]\u@\h \[\e[1;38;5;191m\]\w\[\e[0;38;5;141m\]${branch}${failed}\[\e[0m\]\n\[\e[38;5;191m\]❯\[\e[0m\] "
}
PROMPT_COMMAND=__kx_prompt
