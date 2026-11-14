#
# ~/.bashrc
#
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias ll='ls -lah --color=auto'
alias grep='grep --color=auto'
export PATH="$HOME/.local/bin:$PATH"
export EDITOR=nvim
alias ff='fetch --live'

# prompt: amber path, dim host, red $ on non-zero exit
PS1='\[\e[38;5;179m\]\w\[\e[0m\] \[\e[2m\]\h\[\e[0m\] $( [ $? -eq 0 ] && printf "\[\e[0m\]" || printf "\[\e[38;5;167m\]" )\$\[\e[0m\] '

# animated on a terminal, plain when piped (see bin/fetch)
command -v fetch >/dev/null && fetch
export PATH="$HOME/.npm-global/bin:$PATH"
