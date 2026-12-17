alias ll='ls -alF'
alias gs='git status -sb'
alias gl='git log --oneline --graph -15'
[ -r /usr/lib/git-core/git-sh-prompt ] && . /usr/lib/git-core/git-sh-prompt &&
  PS1='\[\e[1;36m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[33m\]$(__git_ps1 " (%s)")\[\e[0m\]\$ '
