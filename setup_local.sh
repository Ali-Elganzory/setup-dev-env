#!/bin/bash

echo "--- Starting Local Environment Setup ---"

# 1. Install system dependencies (requires sudo privileges)
sudo apt update
sudo apt install -y zsh tmux git curl

# 2. Install uv locally (defaults to ~/.local/bin)
echo "Installing uv locally..."
curl -LsSf https://astral.sh/uv/install.sh | sh

# 3. Make the core engine executable and run it
chmod +x setup_user_env.sh
./setup_user_env.sh "$PWD"

# 4. Change default shell to zsh
echo "Changing default shell to zsh..."
sudo chsh -s $(which zsh) "$USER"

echo "Setup complete! Please log out and log back in to apply the zsh shell."