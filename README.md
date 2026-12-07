# dotfiles

Personal dotfiles for shell, terminal, editor, CLI tools, and project templates.

## Structure

```text
dotfiles/
├── config/
│   ├── bat/
│   │   ├── config
│   │   ├── everforest_dark_medium.tmTheme
│   │   └── tokyonight_night.tmTheme
│   ├── ghostty/
│   │   └── config
│   ├── oh-my-posh/
│   │   ├── everforest_dark_medium.omp.json
│   │   └── tokyonight_night.omp.json
│   ├── zed/
│   │   ├── keymap.json
│   │   └── settings.json
│   └── zsh/
│       ├── .zshenv
│       └── .zshrc
├── templates/
│   └── python/
│       └── pyproject.toml
└── install.sh
```

## Setup

Clone the repository and run the installation script (for Ubuntu/Debian-based distributions):

```bash
# Clone the repository
git clone git@github.com:LucasKiraly/dotfiles.git

# Enter the repository directory
cd dotfiles

# Run the installation script
./install.sh
```
