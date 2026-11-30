# dotfiles

Personal zsh setup: starship, nvm/node, go, rustup/cargo, nvim (via bob),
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

## Dry run

See `install/dryrun/` for a throwaway Docker container to test the Linux
installer safely before running it on a real machine:

```bash
cd install/dryrun
docker compose up -d --build
ssh tester@localhost -p 2222   # password: tester
cd ~/dotfiles && ./install.sh
```
