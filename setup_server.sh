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

echo "Installing gh globally..."
(type -p wget >/dev/null || (sudo apt update && sudo apt install wget -y)) \
	&& sudo mkdir -p -m 755 /etc/apt/keyrings \
	&& out=$(mktemp) && wget -nv -O$out https://cli.github.com/packages/githubcli-archive-keyring.gpg \
	&& cat $out | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null \
	&& sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
	&& sudo mkdir -p -m 755 /etc/apt/sources.list.d \
	&& echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
	&& sudo apt update \
	&& sudo apt install gh -y

echo "Installing docker globally..."
sudo apt update
sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOF
sudo apt update
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo "Installing uv globally..."
curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR="/usr/local/bin" sh

# ==========================================
# 2. SETUP SHARED CACHE & ACLs
# ==========================================
echo "Setting up shared cache directories..."
export SHARED_CACHE_DIR="/shared-dev-cache"
groupadd -f dev-team
mkdir -p $SHARED_CACHE_DIR/{huggingface,torch,uv,pip,keras}
chown -R root:dev-team $SHARED_CACHE_DIR
chmod -R 2775 $SHARED_CACHE_DIR
setfacl -R -d -m g::rwx $SHARED_CACHE_DIR

# ==========================================
# 3. CONFIGURE ENVIRONMENT VARIABLES
# ==========================================
echo "Configuring shared cache environment variables..."
cat << 'EOF' > /etc/profile.d/shared_dev_cache.sh
export HF_HOME="/shared-dev-cache/huggingface"
export TORCH_HOME="/shared-dev-cache/torch"
export UV_CACHE_DIR="/shared-dev-cache/uv"
export PIP_CACHE_DIR="/shared-dev-cache/pip"
export KERAS_HOME="/shared-dev-cache/keras"
EOF
chmod +x /etc/profile.d/shared_dev_cache.sh

if ! grep -q "shared_dev_cache.sh" /etc/zsh/zshenv 2>/dev/null; then
    echo "source /etc/profile.d/shared_dev_cache.sh" >> /etc/zsh/zshenv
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