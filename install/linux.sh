#!/usr/bin/env bash
# Bootstraps a fresh Ubuntu/Debian box with this zsh dotfiles setup:
# zsh, starship, nvm+node, go, php+composer, rustup+cargo, nvim (via bob), tmux (+tpm),
# docker, pyenv, bun, pnpm — then symlinks all the dotfiles into place.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./lib.sh
source "$SCRIPT_DIR/lib.sh"

NODE_VERSION="${NODE_VERSION:-26.13}"

install_apt_packages() {
    step "Install" "apt base packages" "zsh, git, build toolchain, tmux, php + composer, python3 pip+venv, pyenv build deps"
    sudo DEBIAN_FRONTEND=noninteractive apt-get update
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
        zsh git curl wget unzip ca-certificates gnupg jq \
        build-essential pkg-config libssl-dev \
        tmux php-cli php-mbstring php-xml php-curl php-zip composer \
        python3-pip python3-venv \
        libbz2-dev libreadline-dev libsqlite3-dev libncurses5-dev \
        libffi-dev liblzma-dev tk-dev xz-utils zlib1g-dev
}

install_go() {
    if has go; then
        skip "go" "already installed ($(go version))"
        return
    fi
    local goarch filename sha256 expected release_json
    goarch="$(arch)"
    [ "$goarch" = "unsupported" ] && { warn "Unsupported arch for go, skipping"; return; }
    # go.dev's JSON API publishes the sha256 for every release asset, so we
    # verify the download instead of trusting the tarball blind. Fetch once
    # and parse both fields from it, so a release published mid-run can't
    # make the filename and checksum disagree.
    release_json="$(curl -fsSL 'https://go.dev/dl/?mode=json')"
    filename="$(jq -r --arg os linux --arg arch "$goarch" \
        '[.[] | select(.stable) | .files[] | select(.os==$os and .arch==$arch and .kind=="archive")][0].filename' \
        <<< "$release_json")"
    expected="$(jq -r --arg f "$filename" '[.[].files[] | select(.filename==$f)][0].sha256' <<< "$release_json")"
    step "Install" "go" "$filename, sha256-verified against go.dev"
    retry curl -fsSL "https://go.dev/dl/${filename}" -o /tmp/go.tar.gz
    sha256="$(sha256sum /tmp/go.tar.gz | awk '{print $1}')"
    if [ "$sha256" != "$expected" ]; then
        rm -f /tmp/go.tar.gz
        warn "go tarball checksum mismatch (expected $expected, got $sha256) — aborting"
        return 1
    fi
    sudo rm -rf /usr/local/go
    sudo tar -C /usr/local -xzf /tmp/go.tar.gz
    rm -f /tmp/go.tar.gz
}

install_docker() {
    if has docker; then
        skip "docker" "already installed"
        return
    fi
    step "Install" "docker" "docker-ce via official apt repo"
    sudo install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
        sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    sudo chmod a+r /etc/apt/keyrings/docker.gpg
    . /etc/os-release
    echo \
        "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu ${VERSION_CODENAME} stable" | \
        sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
    sudo DEBIAN_FRONTEND=noninteractive apt-get update
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    sudo usermod -aG docker "$USER"
    warn "Log out/in (or run 'newgrp docker') for the docker group change to take effect"
}

install_pyenv() {
    if [ -d "$HOME/.pyenv" ]; then
        skip "pyenv" "already installed"
        return
    fi
    step "Install" "pyenv" "official pyenv.run install script"
    retry bash -c "curl -fsSL https://pyenv.run | bash"
}

main() {
    run_preflight
    set_step_total 28
    install_apt_packages
    install_go
    install_rustup
    install_uutils
    install_rust_cli_tools
    install_bob_and_nvim
    install_nvm_and_node "$NODE_VERSION"
    install_docker
    install_pyenv
    install_bun
    install_pnpm
    install_starship
    install_copilot_cli
    install_carapace
    install_awscli
    install_zsh_plugins
    install_tpm
    install_caveman_skill
    link_dotfiles
    set_default_shell
    install_wsl_zsh_shim
    log "Done! Start a new terminal (or 'exec zsh') to pick up the new shell."
}

main "$@"
