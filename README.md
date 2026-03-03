# AI Development Environment Setup

This repository contains automated provisioning scripts to configure a standardized AI development environment. It supports both full-server multi-user rollouts with a unified cache, and individual local machine setups.

## 📂 Project Files

* `setup_server.sh` - Orchestrator for setting up a multi-user server and shared caches.
* `add_server_user.sh` - Script to provision new users on an already-configured server.
* `setup_local.sh` - Orchestrator for setting up a single user's local machine.
* `setup_user_env.sh` - Core engine that installs Oh My Zsh, Tmux plugins, and dotfiles.
* `template.zshrc` - Standardized Zsh configuration.
* `template.tmux.conf` - Standardized Tmux configuration.

---

## 🚀 Quick Start: Which script do I run?

Choose the script that matches your usecase.

### 1. Multi-User Server Setup (`setup_server.sh`)
**Usecase:** You are an admin setting up a new centralized AI server for the team. It configures shared directories to save 1,000s of gigabytes of redundant model downloads.
**Where to clone:** Clone this repository into a central administrative directory, named `/opt/setup-dev-env`.
```bash
sudo git clone https://github.com/ali-elganzory/setup-dev-env.git /opt/setup-dev-env
cd /opt/setup-dev-env
```
**Execution:** Must be run as root. You can optionally pass usernames to create them immediately, or pass no arguments to strictly set up the infrastructure.

```bash
# Setup infrastructure only
sudo ./setup_server.sh

# Setup infrastructure AND create users
sudo ./setup_server.sh developer1 developer2
```

**Note:** Passwords will be auto-generated and printed to the console.

### 2. Add Users to an Existing Server (`add_server_user.sh`)
**Usecase:** The server is already set up, and you need to onboard one or more new team members to the shared environment.
**Where to clone:** Clone this repository into a central administrative directory, named `/opt/setup-dev-env`.
```bash
sudo git clone https://github.com/ali-elganzory/setup-dev-env.git /opt/setup-dev-env
cd /opt/setup-dev-env
```
**Execution:** Must be run as root. Pass the new usernames as arguments.

```bash
sudo ./add_server_user.sh new_developer researcher1
```

### 3. Single-User Local Setup (`setup_local.sh`)
**Usecase:** You are a developer who pulled this repository to your personal laptop or isolated VM and want the standard shell tools without the shared group caching.
**Where to clone:** Clone this repository into your home directory, named `~/setup-dev-env`.
```bash
git clone https://github.com/ali-elganzory/setup-dev-env.git ~/setup-dev-env
cd ~/setup-dev-env
```
**Execution:** Run as your normal user (will prompt for `sudo` to install base packages).

```bash
./setup_local.sh
```

---

## 💻 The User Environment

Whether deployed on the server or locally, every configured user receives a highly optimized, modular terminal environment out of the box.

### Core Features (Available to All Users)

- **Shell:** `zsh` set as the default login shell.
- **Framework:** Oh My Zsh.
- **Theme:** Powerlevel10k (instant prompt enabled).
- **Zsh Plugins:** Autosuggestions, syntax highlighting, fzf, git, docker, and history-substring-search.
- **Multiplexer:** `tmux` configured with `Ctrl+a` prefix, mouse support, 100,000 line history limit, and the Tmux Plugin Manager (TPM). Sessions auto-attach on SSH login.
- **Fuzzy Finder:** `fzf` installed with default keybindings (e.g., `Ctrl+R` for reverse history search).

### Server vs. Local User Differences

Because the server is designed to save massive amounts of storage and bandwidth by pooling data, a server user's underlying paths will differ from a standard local setup. Here is a sample of those differences:

| Feature | Server User | Local User |
| :--- | :--- | :--- |
| **`uv` Installation Path** | `/usr/local/bin/uv` (Global) | `~/.local/bin/uv` (User-specific) |
| **Hugging Face Cache** | `/mnt/shared-ai-cache/huggingface` | `~/.cache/huggingface` |
| **PyTorch Cache** | `/mnt/shared-ai-cache/torch` | `~/.cache/torch` |
| **`uv` / Pip Cache** | `/mnt/shared-ai-cache/uv` | `~/.cache/uv` |
| **Group Memberships** | Added to the `ai-team` group | Standard default groups |
| **File Permissions** | Downloads inherit `ai-team` read/write | Standard strict user ownership |
