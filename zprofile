typeset -U path PATH fpath FPATH

fpath=(/opt/homebrew/share/zsh/site-functions(N-/) $fpath)
export FPATH

path=(
    "${XDG_DATA_HOME}/mise/shims"(N-/)
    "${XDG_BIN_HOME}"(N-/)
    "${HOME}/.cargo/bin"(N-/)
    "${GOPATH}/bin"(N-/)
    /opt/homebrew/{bin,sbin}(N-/)
    $path
    "${GCLOUD_SDK_DIR}/bin"(N-/)
)

# vi: ft=zsh
