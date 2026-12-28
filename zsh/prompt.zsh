autoload -Uz add-zsh-hook

_prompt_git() {
    local out line branch oid dirty
    PROMPT_GIT=''

    out=$(command git --no-optional-locks status --porcelain=v2 --branch 2>/dev/null) || return 0

    for line in "${(@f)out}"; do
        case "${line}" in
            '# branch.oid '*) oid="${line#'# branch.oid '}" ;;
            '# branch.head '*) branch="${line#'# branch.head '}" ;;
            '#'*) ;;
            ?*)
                dirty='%F{magenta}*%f'
                break
                ;;
        esac
    done

    [[ "${branch}" == '(detached)' ]] && branch="${oid[1,8]}"

    PROMPT_GIT=" %F{cyan}(${branch//\%/%%})%f${dirty}"
}

add-zsh-hook precmd _prompt_git

if [[ -n ${SSH_CONNECTION}${SSH_CLIENT}${SSH_TTY} ]]; then
    PROMPT_HOST='%F{blue}%n@%m%f '
else
    PROMPT_HOST=''
fi

setopt PROMPT_SUBST

PROMPT='
${PROMPT_HOST}%~${PROMPT_GIT}
%(?.%F{magenta}.%F{red})%#%f '
