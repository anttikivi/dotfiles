typeset -U path PATH fpath FPATH

# mise installs Homebrew packages here without installing Homebrew itself.
fpath=(/opt/homebrew/share/zsh/site-functions(N-/) $fpath)
export FPATH

path=(
    "${XDG_DATA_HOME}/mise/shims"(N-/)
    "${HOME}/.local/opt/vim/bin"(N-/)
    "${XDG_BIN_HOME}"(N-/)
    "${HOME}/.cargo/bin"(N-/)
    "${GOPATH}/bin"(N-/)
    /opt/homebrew/{bin,sbin}(N-/)
    $path
    /Applications/Ghostty.app/Contents/MacOS(N-/)
    "${GCLOUD_SDK_DIR}/bin"(N-/)
)

# vi: ft=zsh
