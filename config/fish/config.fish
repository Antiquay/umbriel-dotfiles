if status is-interactive
    if type -q eza
        alias ls 'eza -al --color=always --group-directories-first --icons=always'
        alias la 'eza -a --color=always --group-directories-first --icons=always'
        alias ll 'eza -l --color=always --group-directories-first --icons=always'
        alias lt 'eza -aT --color=always --group-directories-first --icons=always'
    end
    # man pages through bat, as on CachyOS
    type -q bat; and set -x MANPAGER "sh -c 'col -bx | bat -l man -p'"
end

alias n nvim
fish_add_path -g ~/.local/bin

test -f ~/.config/fish/user.fish; and source ~/.config/fish/user.fish

function fish_greeting
end
