#!/usr/bin/env bash
# Bootstraps a fresh macOS box with this zsh dotfiles setup:
# zsh, starship, nvm+node, go, php+composer, rustup+cargo, nvim (via bob), tmux (+tpm),
# OrbStack (Docker-compatible), pyenv, bun, pnpm — then symlinks the dotfiles.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./lib.sh
source "$SCRIPT_DIR/lib.sh"

NODE_VERSION="${NODE_VERSION:-26.13}"

install_homebrew() {
    if has brew; then
        skip "Homebrew" "already installed"
        return
    fi
    step "Install" "Homebrew" "official install.sh script"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    if [ -x /opt/homebrew/bin/brew ]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [ -x /usr/local/bin/brew ]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
}

install_brew_packages() {
    step "Install" "brew base packages" "zsh, git, tmux, go, php + composer, pyenv build deps"
    brew install zsh git tmux go php composer openssl readline sqlite3 xz zlib tcl-tk pyenv
}

install_orbstack() {
    if [ -d "/Applications/OrbStack.app" ]; then
        skip "OrbStack" "already installed"
        return
    fi
    step "Install" "OrbStack" "Docker-compatible engine, replaces Docker Desktop (cask)"
    brew install --cask orbstack
    warn "Open OrbStack.app once manually to finish setup and start the Docker engine"
}

install_ghostty() {
    if [ -d "/Applications/Ghostty.app" ]; then
        skip "Ghostty" "already installed"
        return
    fi
    step "Install" "Ghostty" "terminal emulator (cask)"
    brew install --cask ghostty
}

install_carapace_macos() {
    if has carapace; then
        skip "carapace" "already installed"
        return
    fi
    step "Install" "carapace" "multi-shell completion engine (brew)"
    brew install carapace
}

install_awscli_macos() {
    if has aws; then
        skip "aws cli" "already installed"
        return
    fi
    step "Install" "aws cli" "via Homebrew"
    brew install awscli
}

main() {
    run_preflight
    set_step_total 27
    install_homebrew
    install_brew_packages
    install_rustup
    install_uutils
    install_rust_cli_tools
    install_bob_and_nvim
    install_nvm_and_node "$NODE_VERSION"
    install_orbstack
    install_ghostty
    install_bun
    install_pnpm
    install_starship
    install_copilot_cli
    install_carapace_macos
    install_awscli_macos
    install_zsh_plugins
    install_tpm
    install_caveman_skill
    link_dotfiles
    set_default_shell
    log "Done! Start a new terminal (or 'exec zsh') to pick up the new shell."
}

main "$@"
