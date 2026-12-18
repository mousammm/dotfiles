export HISTSIZE=100000
export HISTFILESIZE=$HISTSIZE
shopt -s histappend
export HISTCONTROL=ignoreboth
export HISTFILE="/home/$USER/.cache/.bash_history"
stty -ixon
shopt -s checkwinsize

alias ls='ls --color=auto'
alias l='ls -l'
alias ll='ls -lSah --group-directories-first'
#alias vim='nvim'
alias kkk='kitten icat --align left'

export EDITOR=nvim
export LESS="--incsearch"
export LS_COLORS="$LS_COLORS:di=01;34:ex=04;33:" # underline in scripts files

set -o vi
set keyseq-timeout 0
export PS1="\w \n "
