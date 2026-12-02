#!/usr/bin/env bash
# nvim configuration
ln -sfn $PWD/nvim-config $HOME/.config/nvim

# mprocs configuration (for Bonza)
ln -sfn $PWD/mprocs $HOME/.config/mprocs

# startship configuration
ln -sfn $PWD/starship/starship.toml $HOME/.config/starship.toml

# kitty configuration
ln -sfn $PWD/kitty $HOME/.config/kitty

# tmux install tpm
if [ ! -d "$HOME/.tmux/plugins/tpm" ] ; then
    git clone https://github.com/tmux-plugins/tpm $HOME/.tmux/plugins/tpm
fi

# copy tmux plugins
mkdir -p $HOME/.config/tmux
ln -sfn $PWD/tmux/plugins $HOME/.config/tmux/plugins

# tmux config
ln -sfn $PWD/tmux/.tmux.conf $HOME/.tmux.conf

# zsh config
ln -sfn $PWD/zsh/.zsh_aliases $HOME/.zsh_aliases
ln -sfn $PWD/zsh/.zshrc $HOME/.zshrc
ln -sfn $PWD/zsh/.zshenv $HOME/.zshenv

# agent skills
mkdir -p $HOME/.agents/skills
ln -sfn $PWD/skills/elliot-prefs $HOME/.agents/skills/elliot-prefs
ln -sfn $HOME/.agents/vendor/caveman/skills/caveman $HOME/.agents/skills/caveman

