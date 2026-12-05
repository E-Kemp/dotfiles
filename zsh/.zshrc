eval "$(starship init zsh)"
export STARSHIP_CONFIG="$HOME/.config/starship.toml"

autoload -Uz compinit && compinit

# carapace: multi-shell completion engine
export CARAPACE_BRIDGES='zsh'
command -v carapace >/dev/null 2>&1 && source <(carapace _carapace zsh)

# history-based suggestions + syntax highlighting
[ -s "$HOME/.zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ] && \
    source "$HOME/.zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
[ -s "$HOME/.zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ] && \
    source "$HOME/.zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# uutils coreutils (Rust reimplementation), aliased over GNU coreutils
if command -v coreutils >/dev/null 2>&1; then
    for util in $(coreutils --list); do
        case "$util" in
            '['|test|true|false) continue ;;
        esac
        alias "$util"="coreutils $util"
    done
    unset util
fi

# rust CLI tool replacements (rg, fd installed unaliased; bat/eza take over cat/ls)
command -v bat >/dev/null 2>&1 && alias cat="bat"
command -v eza >/dev/null 2>&1 && alias ls="eza"

# nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# go (official tarball install)
export PATH="$PATH:/usr/local/go/bin:$HOME/go/bin"

# nvim (bob-managed)
export PATH="$PATH:$HOME/.local/bin"
export PATH="$PATH:$HOME/.local/share/bob/nvim-bin"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
#
# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
command -v pyenv >/dev/null 2>&1 && eval "$(pyenv init - zsh)"

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  ":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac

# Aliases and local configs
source "$HOME/.zsh_aliases"
[ -s "$HOME/.zsh_aliases.local" ] && source "$HOME/.zsh_aliases.local"
[ -s "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
