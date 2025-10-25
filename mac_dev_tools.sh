#!/bin/bash

# macOS Developer Tools Installer
# Installs zsh tools, CLI utilities, Docker, pyenv, Ruby

set -e  # Exit on any error
set -x  # Print commands

# ----------------------------------------
# 0. Check for Homebrew
# ----------------------------------------
if ! command -v brew &>/dev/null; then
  echo "❌ Homebrew not found. Please install Homebrew first."
  exit 1
fi

brew update

# ----------------------------------------
# 1. Install zsh & plugins
# ----------------------------------------
brew install zsh
brew install zsh-autosuggestions
brew install zsh-syntax-highlighting

# Add plugins to .zshrc if not already present
ZSHRC="$HOME/.zshrc"

if ! grep -q "zsh-autosuggestions" "$ZSHRC"; then
  echo "# zsh-autosuggestions" >> "$ZSHRC"
  echo "source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh" >> "$ZSHRC"
fi

if ! grep -q "zsh-syntax-highlighting" "$ZSHRC"; then
  echo "# zsh-syntax-highlighting" >> "$ZSHRC"
  echo "source $(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" >> "$ZSHRC"
fi

# ----------------------------------------
# 2. CLI Utilities
# ----------------------------------------
brew install htop tree jq watch

# ----------------------------------------
# 3. Docker (via Homebrew Cask)
# ----------------------------------------
brew install --cask docker

echo "💡 Note: Docker Desktop requires manual launch and login the first time."
echo "👉 Open Docker from Applications or run: open -a Docker"

# ----------------------------------------
# 4. pyenv for managing Python versions
# ----------------------------------------
brew install pyenv

# Add pyenv init to shell
if ! grep -q 'pyenv init' "$ZSHRC"; then
  echo '# pyenv setup' >> "$ZSHRC"
  echo 'export PYENV_ROOT="$HOME/.pyenv"' >> "$ZSHRC"
  echo 'export PATH="$PYENV_ROOT/bin:$PATH"' >> "$ZSHRC"
  echo 'eval "$(pyenv init --path)"' >> "$ZSHRC"
  echo 'eval "$(pyenv init -)"' >> "$ZSHRC"
fi

# ----------------------------------------
# 5. Ruby
# ----------------------------------------
brew install ruby

# Add Ruby to path if needed
if ! grep -q '/opt/homebrew/opt/ruby/bin' "$ZSHRC"; then
  echo 'export PATH="/opt/homebrew/opt/ruby/bin:$PATH"' >> "$ZSHRC"
fi

# ----------------------------------------
# Done
# ----------------------------------------
echo "✅ All tools installed."
echo "💡 Please restart your terminal or run: source ~/.zshrc"

