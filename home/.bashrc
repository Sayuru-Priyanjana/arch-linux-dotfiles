#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '
# >>> plasmify:begin (managed by Plasmify, edits inside will be lost) >>>
case $- in *i*)
    command -v starship >/dev/null && eval "$(starship init bash)"
    command -v zoxide >/dev/null && eval "$(zoxide init bash --cmd cd)"
    if command -v fastfetch >/dev/null; then
        if [ -n "$KITTY_WINDOW_ID$KONSOLE_VERSION$GHOSTTY_RESOURCES_DIR" ] || [ "$TERM_PROGRAM" = WezTerm ]; then
            fastfetch --logo-type kitty
        elif [ "${TERM#foot}" != "$TERM" ]; then
            fastfetch --logo-type sixel
        else
            fastfetch
        fi
    fi
;; esac
# <<< plasmify:end <<<
export PATH="$HOME/.local/bin:$PATH"
