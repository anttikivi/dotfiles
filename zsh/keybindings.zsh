bindkey -e

autoload -Uz edit-command-line
zle -N edit-command-line
bindkey "^X^E" edit-command-line

bindkey "^P" history-search-backward
bindkey "^Y" accept-and-hold
bindkey "^N" insert-last-word

# /etc/zshrc binds these keys before "bindkey -e" switches the keymap, so they
# have to be bound again. Home, End, and the arrow keys have two codes each
# because terminals send different ones depending on the cursor key mode.
bindkey "^[[3~" delete-char
bindkey "^[[H" beginning-of-line
bindkey "^[OH" beginning-of-line
bindkey "^[[F" end-of-line
bindkey "^[OF" end-of-line

autoload -Uz up-line-or-beginning-search
zle -N up-line-or-beginning-search
bindkey "^[[A" up-line-or-beginning-search
bindkey "^[OA" up-line-or-beginning-search

autoload -Uz down-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey "^[[B" down-line-or-beginning-search
bindkey "^[OB" down-line-or-beginning-search
