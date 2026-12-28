typeset -U path PATH

if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv zsh)"
fi

path=(
    "${HOME}"/.local/opt/{zls,vim,nvim,composer}/bin(N-/)
    "${XDG_BIN_HOME}"(N-/)
    "${HOME}/.cargo/bin"(N-/)
    "${GOPATH}/bin"(N-/)
    "${UV_INSTALL_DIR}"(N-/)
    "${XDG_CONFIG_HOME}/composer/vendor/bin"(N-/)
    "${HOME}/.local/opt/zig"(N-/)
    $path
    /Applications/Ghostty.app/Contents/MacOS(N-/)
    "${GCLOUD_SDK_DIR}/bin"(N-/)
)

# vi: ft=zsh
