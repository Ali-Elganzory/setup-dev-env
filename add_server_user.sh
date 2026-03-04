#!/bin/bash

# Ensure the script is run as root
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root (e.g., sudo bash add_server_user.sh <username>)"
  exit 1
fi

# Ensure at least one username was passed as an argument
if [ "$#" -eq 0 ]; then
    echo "Usage: $0 <username1> [username2 ...]"
    exit 1
fi

SETUP_DIR="/opt/setup-dev-env"

# Verify the server has been initialized
if [ ! -d "$SETUP_DIR" ]; then
    echo "Error: Server setup directory ($SETUP_DIR) not found."
    echo "Please ensure the server was initially set up using setup_server.sh."
    exit 1
fi

echo -e "\n--- Adding New Server Users ---"
printf "%-20s | %-20s\n" "Username" "Password"
echo "------------------------------------------------------"

for NEW_USER in "$@"; do
    if id "$NEW_USER" &>/dev/null; then
        printf "%-20s | %-20s\n" "$NEW_USER" "(User already exists)"
        continue
    fi

    # Generate a random 12-character password
    PASSWORD=$(openssl rand -base64 12)

    # Create user with zsh, create home dir, and add to the shared dev-team cache group
    useradd -m -s /usr/bin/zsh -G dev-team,sudo "$NEW_USER"
    
    # Set the generated password
    echo "$NEW_USER:$PASSWORD" | chpasswd

    # Run the core engine AS the new user, pointing to the global setup dir
    su - "$NEW_USER" -c "$SETUP_DIR/setup_user_env.sh $SETUP_DIR"

    printf "%-20s | %-20s\n" "$NEW_USER" "$PASSWORD"
done

echo "------------------------------------------------------"