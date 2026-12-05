# dotfiles

Personal zsh setup: starship, nvm/node, go, php/composer, rustup/cargo, nvim (via bob),
tmux (+tpm), docker/orbstack, pyenv, bun, pnpm, uutils coreutils, carapace,
zsh-autosuggestions, zsh-syntax-highlighting.

## Install on a fresh machine

```bash
curl -fsSL https://raw.githubusercontent.com/E-Kemp/dotfiles/main/install/bootstrap.sh | bash
```

This clones the repo to `~/.dotfiles` (or pulls/updates it if already
present), then runs `install.sh`, which detects the OS (Linux/macOS) and
runs the matching installer under `install/`. It installs every tool listed
above, then symlinks the dotfiles into place.

Alternatively, clone manually and run it yourself:

```bash
git clone https://github.com/E-Kemp/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

## Update

Run `dotup` (alias in `zsh/.zsh_aliases`) to pull the latest dotfiles and
re-run the installer.

## Tools and install methods

Legend: 🐧 apt · 🍺 brew · 🦀 cargo · 🔗 official script/download · 🐙 git clone · ➖ n/a

Grouped by type.

| Tool | Linux | macOS |
|---|---|---|
| **Base packages** | | |
| [Homebrew](https://brew.sh) | ➖ | 🔗 |
| [zsh](https://www.zsh.org) | 🐧 | 🍺 |
| [git](https://git-scm.com) | 🐧 | 🍺 |
| [tmux](https://github.com/tmux/tmux) | 🐧 | 🍺 |
| [jq](https://jqlang.github.io/jq/) | 🐧 | ➖ |
| curl | 🐧 | ➖ |
| wget | 🐧 | ➖ |
| unzip | 🐧 | ➖ |
| build toolchain + pyenv build deps | 🐧 | 🍺 |
| python3 pip + venv (for Mason python tools) | 🐧 | ➖ |
| **Languages** | | |
| [go](https://go.dev/dl/) | 🔗 sha256-verified tarball | 🍺 |
| [rustup/cargo](https://rustup.rs) | 🔗 | 🔗 |
| [php + composer](https://getcomposer.org) | 🐧 | 🍺 |
| [pyenv](https://github.com/pyenv/pyenv) | 🔗 | 🍺 |
| [nvm](https://github.com/nvm-sh/nvm) + node | 🔗 | 🔗 |
| [bun](https://bun.sh) | 🔗 | 🔗 |
| [pnpm](https://pnpm.io) | 🔗 | 🔗 |
| **Rust CLI tools** | | |
| [uutils coreutils](https://github.com/uutils/coreutils) | 🦀 | 🦀 |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | 🦀 | 🦀 |
| [fd](https://github.com/sharkdp/fd) | 🦀 | 🦀 |
| [bat](https://github.com/sharkdp/bat) | 🦀 | 🦀 |
| [eza](https://github.com/eza-community/eza) | 🦀 | 🦀 |
| **Editor and containers** | | |
| [bob](https://github.com/MordechaiHadad/bob) + neovim | 🦀 | 🦀 |
| docker / [OrbStack](https://orbstack.dev) | 🐧 docker-ce (official apt repo) | 🍺 cask |
| [Ghostty](https://ghostty.org) | ➖ | 🍺 cask |
| **CLI tools** | | |
| [starship](https://starship.rs) | 🔗 | 🔗 |
| [copilot cli](https://github.com/github/copilot-cli) | 🔗 | 🔗 |
| [carapace](https://github.com/carapace-sh/carapace-bin) | 🔗 sha256-verified release | 🍺 |
| [aws cli](https://aws.amazon.com/cli/) | 🔗 official v2 zip | 🍺 |
| **Plugins and skills** | | |
| [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) | 🐙 | 🐙 |
| [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) | 🐙 | 🐙 |
| [tpm](https://github.com/tmux-plugins/tpm) | 🐙 | 🐙 |
| [caveman skill](https://github.com/JuliusBrussee/caveman) | 🐙 | 🐙 |

## Dry run

See `install/dryrun/` for a throwaway Docker container to test the Linux
installer safely before running it on a real machine:

```bash
cd install/dryrun
docker compose up -d --build
ssh tester@localhost -p 2222   # password: tester
cd ~/dotfiles && ./install.sh
```
