# The Zsh options for reference:
# https://zsh.sourceforge.io/Doc/Release/Options.html
setopt AUTO_CD
setopt AUTO_PUSHD

setopt EXTENDED_GLOB

setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_SPACE
setopt SHARE_HISTORY

HISTSIZE=120000
SAVEHIST=100000

eval "$("${HOME}/.local/bin/mise" activate zsh)"

completion_dir="${XDG_CACHE_HOME}/zsh/completions"
[[ -d "${completion_dir}" ]] || mkdir -p -- "${completion_dir}"
for tool in mise uv uvx; do
    (( $+commands[$tool] )) || continue
    bin="${commands[$tool]}"
    file="${completion_dir}/_${tool}"
    if [[ ! -s "${file}" || "${file}" -nt "${bin}" || "${file}" -ot "${bin}" ]]; then
        case "${tool}" in
            mise) mise completion zsh ;;
            uv) uv generate-shell-completion zsh ;;
            uvx) uvx --generate-shell-completion zsh ;;
        esac >| "${file}" && touch -r "${bin}" -- "${file}"
    fi
done
fpath=("${completion_dir}" $fpath)
unset bin completion_dir file tool

autoload -Uz compinit
compinit -d "${XDG_CACHE_HOME}/zsh/zcompdump-${ZSH_VERSION}"

zstyle ':completion:*' matcher-list 'm:{[:lower:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'
# NOTE: This version is truly case insensitive. However, I prefer to only match
# upper case with upper case:
# zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'

if (( $+commands[zoxide] )); then
    eval "$(zoxide init zsh)"
fi

# TODO: See if this should be removed soon.
if [[ -r "${GCLOUD_SDK_DIR}/completion.zsh.inc" ]]; then
    source "${GCLOUD_SDK_DIR}/completion.zsh.inc"
fi

# Find the repository through the ~/.zshrc symlink.
dotfiles="${${(%):-%x}:A:h}"
for file in keybindings prompt aliases; do
    source "${dotfiles}/zsh/${file}.zsh"
done
unset dotfiles file

# vi: ft=zsh
