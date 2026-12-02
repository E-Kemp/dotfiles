#!/usr/bin/env bash
# Shared helpers for install/linux.sh and install/macos.sh.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
has()  { command -v "$1" >/dev/null 2>&1; }

retry() {
    local attempt=1 max=3 delay=2
    until "$@"; do
        if [ "$attempt" -ge "$max" ]; then
            return 1
        fi
        warn "Command failed (attempt $attempt/$max), retrying in ${delay}s: $*"
        sleep "$delay"
        attempt=$((attempt + 1))
        delay=$((delay * 2))
    done
}

# Running counter / total for step numbering (set via set_step_total in each
# OS script's main(), before any step()/skip() calls).
STEP_NUM=0
STEP_TOTAL=0
set_step_total() { STEP_TOTAL="$1"; }

# Uniform per-step feedback: step "Install|Config" "Package/Thing" "What's happening"
step() {
    local kind="$1" name="$2" desc="$3"
    STEP_NUM=$((STEP_NUM + 1))
    printf '\033[1;90m[%s/%s]\033[0m \033[1;32m[%s]\033[0m \033[1m%s\033[0m — %s\n' \
        "$STEP_NUM" "$STEP_TOTAL" "$kind" "$name" "$desc"
}

# Same shape, for steps that found the thing already present and skipped it.
skip() {
    local name="$1" reason="$2"
    STEP_NUM=$((STEP_NUM + 1))
    printf '\033[1;90m[%s/%s] [Skip]\033[0m \033[1m%s\033[0m — %s\n' \
        "$STEP_NUM" "$STEP_TOTAL" "$name" "$reason"
}

arch() {
    case "$(uname -m)" in
        x86_64|amd64) echo "amd64" ;;
        aarch64|arm64) echo "arm64" ;;
        *) echo "unsupported" ;;
    esac
}

install_rustup() {
    if has rustup; then
        step "Update" "rustup/cargo" "already installed, updating stable channel"
        rustup update stable
        return
    fi
    step "Install" "rustup/cargo" "official rustup.rs script, stable channel"
    retry bash -c "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y"
    # shellcheck disable=SC1090
    source "$HOME/.cargo/env"
}

install_uutils() {
    # shellcheck disable=SC1090
    source "$HOME/.cargo/env"
    if has coreutils; then
        skip "uutils coreutils" "already installed"
        return
    fi
    step "Install" "uutils coreutils" "Rust reimplementation of GNU coreutils, via cargo install --locked"
    cargo install --locked coreutils --features unix
}

install_rust_cli_tools() {
    # shellcheck disable=SC1090
    source "$HOME/.cargo/env"
    local entry crate binary
    for entry in "ripgrep:rg" "fd-find:fd" "bat:bat" "eza:eza"; do
        crate="${entry%%:*}"
        binary="${entry##*:}"
        if has "$binary"; then
            skip "$crate" "already installed"
        else
            step "Install" "$crate" "via cargo install --locked (provides $binary)"
            cargo install --locked "$crate"
        fi
    done
}

install_bob_and_nvim() {
    # shellcheck disable=SC1090
    source "$HOME/.cargo/env"
    if ! has bob; then
        step "Install" "bob" "neovim version manager, via cargo install --locked"
        cargo install --locked bob-nvim
    else
        skip "bob" "already installed"
    fi
    mkdir -p "$HOME/.config/bob"
    if [ ! -f "$HOME/.config/bob/config.json" ]; then
        printf '{"add_neovim_binary_to_path": true}' > "$HOME/.config/bob/config.json"
    fi
    local latest current
    latest="$(curl -fsSL https://api.github.com/repos/neovim/neovim/releases/latest | \
        grep -oP '"tag_name":\s*"\K[^"]+' || true)"
    current="$(has nvim && nvim --version 2>/dev/null | head -n1 | awk '{print $2}' || true)"
    if [ -n "$latest" ] && [ "$current" = "$latest" ]; then
        skip "neovim" "already at latest stable ($current)"
    else
        step "Install" "neovim" "${latest:-latest} stable, via bob"
        "$HOME/.cargo/bin/bob" install stable
        "$HOME/.cargo/bin/bob" use stable
    fi
}

install_nvm_and_node() {
    local node_version="${1:-26.13}"
    export NVM_DIR="$HOME/.nvm"
    local nvm_tag
    # Resolve the current latest release at install time instead of a
    # hardcoded pin, so we never silently reinstall a version with a
    # known-fixed vulnerability (see install/check-versions.sh).
    nvm_tag="$(curl -fsSL https://api.github.com/repos/nvm-sh/nvm/releases/latest | \
        grep -oP '"tag_name":\s*"\K[^"]+' || true)"
    [ -z "$nvm_tag" ] && { warn "Couldn't resolve latest nvm tag, falling back to v0.41.0"; nvm_tag="v0.41.0"; }
    local current_tag=""
    if [ -s "$NVM_DIR/nvm.sh" ]; then
        # shellcheck disable=SC1090
        \. "$NVM_DIR/nvm.sh"
        current_tag="v$(nvm --version 2>/dev/null || true)"
    fi
    if [ -n "$current_tag" ] && [ "$current_tag" = "$nvm_tag" ]; then
        skip "nvm" "already at latest ($current_tag)"
    else
        step "Install" "nvm" "$nvm_tag (current: ${current_tag:-none})"
        retry bash -c "curl -o- \"https://raw.githubusercontent.com/nvm-sh/nvm/${nvm_tag}/install.sh\" | bash"
    fi
    # shellcheck disable=SC1090
    \. "$NVM_DIR/nvm.sh"
    if [ -d "$NVM_DIR/versions/node/v$node_version" ] && \
        [ "$(cat "$NVM_DIR/alias/default" 2>/dev/null)" = "$node_version" ]; then
        skip "node" "v$node_version already installed and default"
    else
        step "Install" "node" "v$node_version via nvm, set as default"
        nvm install "$node_version"
        nvm alias default "$node_version"
    fi
}

install_bun() {
    if has bun; then
        step "Update" "bun" "already installed, checking for upgrade"
        bun upgrade || warn "bun upgrade failed (continuing)"
        return
    fi
    step "Install" "bun" "official bun.sh install script"
    retry bash -c "curl -fsSL https://bun.sh/install | bash"
}

install_pnpm() {
    if [ -d "$HOME/.local/share/pnpm" ]; then
        step "Update" "pnpm" "already installed, checking for upgrade"
        "$HOME/.local/share/pnpm/pnpm" self-update || warn "pnpm self-update failed (continuing)"
        return
    fi
    step "Install" "pnpm" "official get.pnpm.io install script"
    retry bash -c "curl -fsSL https://get.pnpm.io/install.sh | sh -"
}

install_starship() {
    if has starship; then
        step "Update" "starship" "already installed, updating to latest"
    else
        step "Install" "starship" "official starship.rs install script"
    fi
    retry bash -c "curl -sS https://starship.rs/install.sh | sh -s -- -y"
}

install_copilot_cli() {
    if has copilot; then
        step "Update" "copilot cli" "already installed, updating to latest"
        copilot update
    else
        step "Install" "copilot cli" "official gh.io install script"
        # Put ~/.local/bin on PATH first so the installer's own
        # `command -v copilot` check succeeds post-install and it skips its
        # interactive "add to PATH?" prompt (.zshrc already adds this dir).
        export PATH="$HOME/.local/bin:$PATH"
        retry bash -c "curl -fsSL https://gh.io/copilot-install | bash"
    fi
    step "Config" "copilot cli" "setting theme to high-contrast"
    copilot config theme high-contrast
}

install_tpm() {
    if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
        step "Install" "tpm" "tmux plugin manager, cloned from GitHub"
        git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
    else
        step "Update" "tpm" "already installed, pulling latest"
        git -C "$HOME/.tmux/plugins/tpm" pull --ff-only || warn "tpm pull failed (continuing)"
    fi
}

install_caveman_skill() {
    local dir="$HOME/.agents/vendor/caveman"
    if [ ! -d "$dir" ]; then
        step "Install" "caveman skill" "agent skill, cloned from GitHub"
        mkdir -p "$HOME/.agents/vendor"
        git clone --depth 1 https://github.com/JuliusBrussee/caveman "$dir"
    else
        step "Update" "caveman skill" "already installed, pulling latest"
        git -C "$dir" pull --ff-only || warn "caveman pull failed (continuing)"
    fi
}

install_zsh_plugins() {
    local plugins_dir="$HOME/.zsh/plugins"
    mkdir -p "$plugins_dir"
    local repo name
    for repo in \
        "zsh-users/zsh-autosuggestions" \
        "zsh-users/zsh-syntax-highlighting"
    do
        name="${repo#*/}"
        if [ ! -d "$plugins_dir/$name" ]; then
            step "Install" "$name" "zsh plugin, cloned from GitHub"
            git clone "https://github.com/$repo" "$plugins_dir/$name"
        else
            step "Update" "$name" "already installed, pulling latest"
            git -C "$plugins_dir/$name" pull --ff-only || warn "$name pull failed (continuing)"
        fi
    done
}

install_carapace() {
    if has carapace; then
        skip "carapace" "already installed"
        return
    fi
    local goarch="$(arch)"
    [ "$goarch" = "unsupported" ] && { warn "Unsupported arch for carapace, skipping"; return; }
    local release_json filename expected sha256
    release_json="$(curl -fsSL https://api.github.com/repos/carapace-sh/carapace-bin/releases/latest)"
    filename="$(jq -r --arg a "linux_${goarch}.tar.gz" '[.assets[] | select(.name | endswith($a))][0].name' <<< "$release_json")"
    expected="$(jq -r --arg f "$filename" '[.assets[] | select(.name==$f)][0].digest' <<< "$release_json" | sed 's/^sha256://')"
    step "Install" "carapace" "$filename, sha256-verified (completion engine)"
    retry curl -fsSL "https://github.com/carapace-sh/carapace-bin/releases/latest/download/${filename}" -o /tmp/carapace.tar.gz
    sha256="$(sha256sum /tmp/carapace.tar.gz | awk '{print $1}')"
    if [ "$sha256" != "$expected" ]; then
        rm -f /tmp/carapace.tar.gz
        warn "carapace tarball checksum mismatch (expected $expected, got $sha256) — aborting"
        return 1
    fi
    sudo tar -xzf /tmp/carapace.tar.gz -C /usr/local/bin carapace
    sudo chmod +x /usr/local/bin/carapace
    rm -f /tmp/carapace.tar.gz
}

install_awscli() {
    if has aws; then
        skip "aws cli" "already installed"
        return
    fi
    local target
    case "$(uname -m)" in
        x86_64) target="x86_64" ;;
        aarch64) target="aarch64" ;;
        *) warn "Unsupported arch for aws cli, skipping"; return ;;
    esac
    step "Install" "aws cli" "official AWS CLI v2 installer"
    retry curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-${target}.zip" -o /tmp/awscliv2.zip
    unzip -q -o /tmp/awscliv2.zip -d /tmp
    sudo /tmp/aws/install --update
    rm -rf /tmp/awscliv2.zip /tmp/aws
}

link_dotfiles() {
    step "Config" "dotfiles" "initializing submodules and symlinking configs (link.sh)"
    git config --global --add safe.directory "$REPO_ROOT"
    (cd "$REPO_ROOT" && git submodule update --init --recursive && ./link.sh)
}

set_default_shell() {
    local zsh_path
    zsh_path="$(command -v zsh)"
    if [ "${SHELL:-}" = "$zsh_path" ]; then
        skip "default shell" "zsh is already the default"
        return
    fi
    step "Config" "default shell" "switching to zsh (may prompt for your password)"
    if ! grep -qx "$zsh_path" /etc/shells 2>/dev/null; then
        echo "$zsh_path" | sudo tee -a /etc/shells >/dev/null
    fi
    chsh -s "$zsh_path" "$USER" || warn "chsh failed, set it manually with: chsh -s $zsh_path"
}

install_wsl_zsh_shim() {
    if ! grep -qi microsoft /proc/version 2>/dev/null; then
        skip "WSL zsh shim" "not running under WSL"
        return
    fi
    local marker="# auto-exec zsh (WSL chsh workaround)"
    if grep -qF "$marker" "$HOME/.bashrc" 2>/dev/null; then
        skip "WSL zsh shim" "already present in .bashrc"
        return
    fi
    step "Config" "WSL zsh shim" "exec zsh from .bashrc, since WSL doesn't always honor chsh"
    cat >> "$HOME/.bashrc" <<EOF

$marker
if [ -t 1 ] && command -v zsh >/dev/null 2>&1 && [ -z "\$ZSH_VERSION" ]; then
    exec zsh
fi
EOF
}

run_preflight() {
    "$INSTALL_DIR/check-versions.sh" || warn "Preflight check failed to fetch some versions (continuing)"
    if [ "${SKIP_PREFLIGHT_PROMPT:-0}" = "1" ] || [ ! -t 0 ]; then
        return
    fi
    echo
    read -r -p "Continue with install? [Y/n] " reply
    case "$reply" in
        [nN]*) log "Aborted by user"; exit 1 ;;
        *) ;;
    esac
}
