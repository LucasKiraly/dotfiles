#!/usr/bin/env bash

set -euo pipefail


# =============================================================================
# CONFIGURATION & HELPERS
# =============================================================================

# Resolve repository root regardless of the caller's working directory
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Ensure ~/.local/bin is on PATH for tools installed during this script
export PATH="$HOME/.local/bin:$PATH"

# Structured log helpers
log_step() { printf "\n==> %s\n" "$1"; }
log_info() { printf "  [ok] %s\n" "$1"; }
log_skip() { printf "  [skip] %s (already installed)\n" "$1"; }

# Create or update a symlink and log the target
link_file() {
  local src="$1"
  local dst="$2"
  ln -sfn "$src" "$dst"
  log_info "$dst -> $src"
}


# =============================================================================
# SYSTEM PACKAGES
# =============================================================================

log_step "Installing system packages (apt)"

# Refresh package index
sudo apt-get update

# Base utilities, shell, CLI tools, and system fonts
sudo apt-get install -y \
  curl \
  git \
  unzip \
  fontconfig \
  zsh \
  zsh-autosuggestions \
  zsh-syntax-highlighting \
  bat \
  eza \
  fd-find \
  fzf \
  zoxide \
  fonts-jetbrains-mono \
  fonts-ibm-plex

log_info "System packages installed"

# Ensure npx is available without conflicting with external Node.js installs
if command -v npx >/dev/null 2>&1; then
  log_skip "npx"
else
  sudo apt-get install -y nodejs npm
  log_info "nodejs and npm (npx)"
fi


# =============================================================================
# APPS & CLI TOOLS
# =============================================================================

log_step "Installing apps and CLI tools"

# Ghostty terminal via Snap
if command -v ghostty >/dev/null 2>&1; then
  log_skip "ghostty"
else
  sudo snap install ghostty --classic
  log_info "ghostty"
fi

# Zed editor via official installer
if command -v zed >/dev/null 2>&1; then
  log_skip "zed"
else
  curl -fsSL https://zed.dev/install.sh | sh
  log_info "zed"
fi

# Oh My Posh prompt engine
mkdir -p "$HOME/.local/bin"
if command -v oh-my-posh >/dev/null 2>&1; then
  log_skip "oh-my-posh"
else
  curl -fsSL https://ohmyposh.dev/install.sh | bash -s -- -d "$HOME/.local/bin"
  log_info "oh-my-posh"
fi

# uv Python package and project manager
if command -v uv >/dev/null 2>&1; then
  log_skip "uv"
else
  curl -LsSf https://astral.sh/uv/install.sh | sh
  log_info "uv"
fi

# Python linter and type checker installed globally via uv
for tool in ruff ty; do
  if command -v "$tool" >/dev/null 2>&1; then
    log_skip "$tool"
  else
    uv tool install "$tool"
    log_info "$tool"
  fi
done


# =============================================================================
# FONTS
# =============================================================================

log_step "Installing Nerd Font"

# JetBrainsMono Nerd Font (fallback icons for Zed's integrated terminal)
if fc-list : family | grep -qi "JetBrainsMono Nerd Font"; then
  log_skip "JetBrainsMono Nerd Font"
else
  oh-my-posh font install JetBrainsMono
  fc-cache -f
  log_info "JetBrainsMono Nerd Font"
fi


# =============================================================================
# DIRECTORIES & SYMLINKS
# =============================================================================

log_step "Creating directories and linking dotfiles"

# XDG directories for Zsh state/cache and application configs
mkdir -p \
  "$HOME/.local/bin" \
  "$HOME/.local/state/zsh" \
  "$HOME/.cache/zsh" \
  "$HOME/.config/bat/themes" \
  "$HOME/.config/ghostty" \
  "$HOME/.config/oh-my-posh" \
  "$HOME/.config/ruff" \
  "$HOME/.config/zed"

# Debian/Ubuntu command-name compatibility symlinks
link_file "/usr/bin/batcat" "$HOME/.local/bin/bat"
link_file "/usr/bin/fdfind" "$HOME/.local/bin/fd"

# Zsh
link_file "$REPO_DIR/config/zsh/.zshenv" "$HOME/.zshenv"
link_file "$REPO_DIR/config/zsh/.zshrc" "$HOME/.zshrc"

# bat
link_file "$REPO_DIR/config/bat/config" "$HOME/.config/bat/config"
link_file \
  "$REPO_DIR/config/bat/tokyonight_night.tmTheme" \
  "$HOME/.config/bat/themes/tokyonight_night.tmTheme"

# Ghostty
link_file "$REPO_DIR/config/ghostty/config" "$HOME/.config/ghostty/config"

# Oh My Posh
link_file \
  "$REPO_DIR/config/oh-my-posh/tokyonight_night.omp.json" \
  "$HOME/.config/oh-my-posh/tokyonight_night.omp.json"

# Ruff
link_file "$REPO_DIR/config/ruff/ruff.toml" "$HOME/.config/ruff/ruff.toml"

# Zed
link_file "$REPO_DIR/config/zed/keymap.json" "$HOME/.config/zed/keymap.json"
link_file "$REPO_DIR/config/zed/settings.json" "$HOME/.config/zed/settings.json"


# =============================================================================
# POST-INSTALL
# =============================================================================

log_step "Running post-install steps"

# Rebuild bat binary cache so the Tokyo Night theme is registered
bat cache --build
log_info "bat theme cache rebuilt"

# Set Zsh as the default login shell if not already configured
ZSH_PATH="$(command -v zsh)"
CURRENT_SHELL="$(getent passwd "$USER" | cut -d: -f7)"
if [[ "$CURRENT_SHELL" == "$ZSH_PATH" ]]; then
  log_skip "default shell (already zsh)"
else
  chsh -s "$ZSH_PATH"
  log_info "default shell set to $ZSH_PATH"
fi

printf "\nDone! Restart your terminal or run 'exec zsh' to apply changes.\n"
