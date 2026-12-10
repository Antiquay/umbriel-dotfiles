function fish_prompt
    set -l directory "$PWD"
    if test "$PWD" = "$HOME"
        set directory '~'
    else if string match -q -- "$HOME/*" "$PWD"
        set directory (string replace -- "$HOME/" '~/' "$PWD")
    end
    printf '%s%s%s' (set_color 61afff) "$directory" (set_color normal)

    set -l branch (command git symbolic-ref --quiet --short HEAD 2>/dev/null)
    if test -n "$branch"
        printf ' %son%s %s %s%s' (set_color 868891) (set_color normal) (set_color c89af1) "$branch" (set_color normal)
    end

    set -l python_files *.py
    if test -n "$VIRTUAL_ENV"; or test -f pyproject.toml; or test -f requirements.txt; or test -f .python-version; or set -q python_files[1]
        set -l python_version (command python --version 2>/dev/null | string replace 'Python ' '')
        if test -n "$python_version"
            printf ' %svia%s %s v%s%s' (set_color 868891) (set_color normal) (set_color ffd153) "$python_version" (set_color normal)
        end
    end

    if command -q docker
        if test -f Dockerfile; or test -f compose.yaml; or test -f docker-compose.yml; or test -n "$DOCKER_CONTEXT"
            set -l context (command docker context show 2>/dev/null)
            if test -n "$context"
                printf ' %svia%s %s %s%s' (set_color 868891) (set_color normal) (set_color 61afff) "$context" (set_color normal)
            end
        end
    end
    printf '\n%s$%s ' (set_color magenta) (set_color normal)
end
