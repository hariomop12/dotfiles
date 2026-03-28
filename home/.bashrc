# Simple clean bashrc

PS1='\u@\h:\w\$ '

alias ll='ls -lah'
alias gs='git status'
alias ga='git add .'


export LS_OPTIONS='--color=auto'
eval "$(dircolors)"


alias y="yazi"
alias c="clear"
alias update="sudo pacman -Syu"
alias devon="sudo systemctl start docker && sudo systemctl start postgresql"
alias devoff="sudo systemctl stop docker postgresql"
alias clean="sudo sync; sudo sh -c 'echo 3 >/proc/sys/vm/drop_caches'"

# opencode
export PATH=/home/hariom/.opencode/bin:$PATH
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
