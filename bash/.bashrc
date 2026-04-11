# If not running interactively, don't do anything (leave this at the top of this file)
[[ $- != *i* ]] && return

# All the default Omarchy aliases and functions
# (don't mess with these directly, just overwrite them here!)
source ~/.local/share/omarchy/default/bash/rc

# Add your own exports, aliases, and functions here.
#
# Make an alias for invoking commands you use constantly
# alias p='python'
#

# Load Custom Aliases
if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# Load Custom Functions
if [ -f ~/.bash_functions ]; then
    . ~/.bash_functions
fi
