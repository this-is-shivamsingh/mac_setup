#!/bin/bash

# macOS Post-Homebrew Setup Script
# Installs: VS Code, Python 3, pip, Git, NVM, Node.js

set -e  # Exit on error
set -x  # Print commands as they run

# Ensure Homebrew is available
if ! command -v brew &>/dev/null; then
  echo "❌ Homebrew is not installed. Please install it first."
  exit 1
fi

# Update Homebrew
brew update

# -------------------------------------------------------------
# 1. Install Visual Studio Code
# -------------------------------------------------------------
if ! brew list --cask visual-studio-code &>/dev/null; then
  brew install --cask visual-studio-code
else
  echo "✅ VS Code already installed."
fi

# -------------------------------------------------------------
# 2. Install Python 3 and pip
# -------------------------------------------------------------
if ! command -v python3 &>/dev/null; then
  brew install python
else
  echo "✅ Python 3 already installed."
fi

# Upgrade pip
pip3 install --upgrade pip

# -------------------------------------------------------------
# 3. Install Git
# -------------------------------------------------------------
if ! command -v git &>/dev/null; then
  brew install git
else
  echo "✅ Git already installed."
fi

# -------------------------------------------------------------
# 4. Install NVM and latest Node.js
# -------------------------------------------------------------
if [ ! -d "$HOME/.nvm" ]; then
  brew install nvm
  mkdir -p ~/.nvm

  NVM_INIT='
# >>> NVM setup >>>
export NVM_DIR="$HOME/.nvm"
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"
[ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"
# <<< NVM setup <<<
'

  # Append NVM config to shell profiles
  echo "$NVM_INIT" >> ~/.zshrc
  echo "$NVM_INIT" >> ~/.bash_profile
  echo "$NVM_INIT" >> ~/.zprofile

  # Load NVM in current shell
  export NVM_DIR="$HOME/.nvm"
  source /opt/homebrew/opt/nvm/nvm.sh
else
  echo "✅ NVM already installed."
  export NVM_DIR="$HOME/.nvm"
  source /opt/homebrew/opt/nvm/nvm.sh
fi

# Install latest Node.js and set as default
nvm install node
nvm use node
nvm alias default node

# -------------------------------------------------------------
# Done
# -------------------------------------------------------------
echo "🎉 All tools installed. Restart your terminal or run:"
echo "    source ~/.zshrc"

