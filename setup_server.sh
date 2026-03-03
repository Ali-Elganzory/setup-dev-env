#!/bin/bash

# Ensure the script is run as root
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root (e.g., sudo bash setup_server.sh [username1] [username2])"
  exit 1
fi

SETUP_DIR="/opt/setup-dev-env"
mkdir -p "$SETUP_DIR"

# Copy templates and the core engine to the global staging area
cp template.zshrc template.tmux.conf template.p10k.zsh setup_user_env.sh "$SETUP_DIR/"
chmod +x "$SETUP_DIR/setup_user_env.sh"

echo "--- Starting AI Server Setup ---"

# ==========================================
# 1. DEPENDENCIES & GLOBAL UV
# ==========================================
echo "Installing system dependencies..."
apt update
apt install -y zsh tmux git acl curl openssl

echo "Installing uv globally..."
curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR="/usr/local/bin" sh

# ==========================================
# 2. SETUP SHARED CACHE & ACLs
# ==========================================
echo "Setting up shared cache directories..."
groupadd -f ai-team
mkdir -p /mnt/shared-ai-cache/{huggingface,torch,uv,pip,keras}
chown -R root:ai-team /mnt/shared-ai-cache
chmod -R 2775 /mnt/shared-ai-cache
setfacl -R -d -m g::rwx /mnt/shared-ai-cache

# ==========================================
# 3. CONFIGURE ENVIRONMENT VARIABLES
# ==========================================
echo "Configuring shared cache environment variables..."
cat << 'EOF' > /etc/profile.d/ai_shared_cache.sh
export HF_HOME="/mnt/shared-ai-cache/huggingface"
export TORCH_HOME="/mnt/shared-ai-cache/torch"
export UV_CACHE_DIR="/mnt/shared-ai-cache/uv"
export PIP_CACHE_DIR="/mnt/shared-ai-cache/pip"
export KERAS_HOME="/mnt/shared-ai-cache/keras"
EOF
chmod +x /etc/profile.d/ai_shared_cache.sh

if ! grep -q "ai_shared_cache.sh" /etc/zsh/zshenv 2>/dev/null; then
    echo "source /etc/profile.d/ai_shared_cache.sh" >> /etc/zsh/zshenv
fi

# ==========================================
# 4. DELEGATE USER CREATION
# ==========================================
# Check if any arguments (usernames) were passed to the script
if [ "$#" -gt 0 ]; then
    echo -e "\n--- Handing off to User Creation Script ---"
    
    # Ensure the secondary script is executable
    if [ -f "./add_server_user.sh" ]; then
        chmod +x ./add_server_user.sh
        # Pass all arguments exactly as received to the user creation script
        ./add_server_user.sh "$@"
    else
        echo "Error: add_server_user.sh not found in the current directory."
        echo "Server setup completed, but user creation failed."
        exit 1
    fi
else
    echo -e "\n--- No users provided. Skipping user creation. ---"
fi

echo -e "\n--- Server Setup Complete! ---"