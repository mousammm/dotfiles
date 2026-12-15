if [ -f ~/.bashrc ]; then
    source ~/.bashrc
fi

if [[ -e "$HOME/opt/setup.sh" ]]; then 
    source "$HOME/opt/setup.sh"
fi

