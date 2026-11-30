#!/usr/bin/env bash
# Bootstrap entry point for: curl -fsSL <raw-url> | bash
# Clones the dotfiles repo (or updates it if already present), then runs install.sh.
set -euo pipefail

REPO_URL="https://github.com/E-Kemp/dotfiles.git"
TARGET="$HOME/.dotfiles"

if [ -d "$TARGET/.git" ]; then
    git -C "$TARGET" pull --ff-only
    git -C "$TARGET" submodule update --init --recursive
else
    git clone --recurse-submodules "$REPO_URL" "$TARGET"
fi

cd "$TARGET"
exec ./install.sh
