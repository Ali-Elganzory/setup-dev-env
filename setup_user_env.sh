#!/bin/bash
# This script is executed locally by the user. 
# It expects the path to the template directory as the first argument.

TEMPLATE_DIR="${1:-$PWD}"

echo "Configuring shell environment for $USER..."

# 1. Install Oh My Zsh (Headless)
RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

# 2. Clone Powerlevel10k & Plugins
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
git clone https://github.com/zsh-users/zsh-autosuggestions "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"

# 3. Install FZF
git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
~/.fzf/install --all --key-bindings --completion --no-update-rc

# 4. Install Tmux Plugin Manager
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

# 5. Copy Configurations
cp "$TEMPLATE_DIR/template.zshrc" ~/.zshrc
cp "$TEMPLATE_DIR/template.tmux.conf" ~/.tmux.conf
cp "$TEMPLATE_DIR/template.p10k.zsh" ~/.p10k.zsh

echo "User environment configuration complete."