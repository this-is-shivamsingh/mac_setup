#!/bin/bash

# macOS setup script for Apple Silicon (M1, M2, M3, M4)

# Exit immediately if a command exits with a non-zero status
set -e

# Print each command before executing
set -x

# Check for Rosetta (required for some x86_64 binaries)
if ! /usr/bin/pgrep oahd >/dev/null 2>&1; then
  echo "Installing Rosetta..."
  /usr/sbin/softwareupdate --install-rosetta --agree-to-license
fi

# -------------------------------------------------------------
# 1. Install Homebrew
# -------------------------------------------------------------
if ! command -v brew &>/dev/null; then
  echo "Installing Homebrew..."
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
  eval "$(/opt/homebrew/bin/brew shellenv)"
else
  echo "Homebrew already installed."
fi

# -------------------------------------------------------------
# 2. Install VS Code
# -------------------------------------------------------------
if ! brew list --cask visual-studio-code &>/dev/null; then
  echo "Installing Visual Studio Code..."
  brew install --cask visual-studio-code
else
  echo "VS Code already installed."
fi

# -------------------------------------------------------------
# 3. Install Python 3 (latest) and pip
# -------------------------------------------------------------
if ! brew list python@3 &>/dev/null; then
  echo "Installing Python 3..."
  brew install python
else
  echo "Python already installed."
fi

# Make sure pip is upgraded
pip3 install --upgrade pip

# -------------------------------------------------------------
# 4. Install Git
# -------------------------------------------------------------
if ! command -v git &>/dev/null; then
  echo "Installing Git..."
  brew install git
else
  echo "Git already installed."
fi

# -------------------------------------------------------------
# 5. Install NVM and latest Node.js
# -------------------------------------------------------------
if [ ! -d "$HOME/.nvm" ]; then
  echo "Installing NVM..."
  brew install nvm
  mkdir -p ~/.nvm

  # Setup NVM in shell profile
  NVM_SETUP='
# NVM Configuration
export NVM_DIR="$HOME/.nvm"
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"
[ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"
'
  echo "$NVM_SETUP" >> ~/.zprofile
  echo "$NVM_SETUP" >> ~/.bash_profile
  echo "$NVM_SETUP" >> ~/.zshrc
  source ~/.zprofile
fi

# Load NVM and install latest Node
export NVM_DIR="$HOME/.nvm"
source /opt/homebrew/opt/nvm/nvm.sh
nvm install node
nvm use node
nvm alias default node

# -------------------------------------------------------------
# Done
# -------------------------------------------------------------
echo "✅ Setup complete. Restart your terminal to apply all changes."

