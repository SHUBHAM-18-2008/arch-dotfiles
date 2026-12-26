#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

# Random animated Pokemon GIF in kitty
if [ -n "$KITTY_WINDOW_ID" ] && [ -d "$HOME/Pictures/pokemon-gifs" ]; then
  gif=$(find "$HOME/Pictures/pokemon-gifs" -type f -name '*.gif' | shuf -n 1)
  [ -n "$gif" ] && kitten icat --align=left "$gif"
  command -v fastfetch >/dev/null && fastfetch --logo none
fi

# SLSsteam: Add wrapper to PATH
export PATH="$HOME/.local/share/SLSsteam/path:$PATH"
