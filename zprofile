typeset -U path PATH

if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv zsh)"
fi

path=(
    "${XDG_DATA_HOME}/mise/shims"(N-/)
    "${HOME}"/.local/opt/{vim,composer}/bin(N-/)
    "${XDG_BIN_HOME}"(N-/)
    "${HOME}/.cargo/bin"(N-/)
    "${GOPATH}/bin"(N-/)
    "${XDG_CONFIG_HOME}/composer/vendor/bin"(N-/)
    $path
    /Applications/Ghostty.app/Contents/MacOS(N-/)
    "${GCLOUD_SDK_DIR}/bin"(N-/)
)

# vi: ft=zsh
