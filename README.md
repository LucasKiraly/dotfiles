# dotfiles

Personal dotfiles for shell, terminal, editor, and CLI tools.

## Structure

```text
dotfiles/
├── config/
│   ├── bat/
│   │   ├── config
│   │   └── tokyonight_night.tmTheme
│   ├── ghostty/
│   │   └── config
│   ├── oh-my-posh/
│   │   └── tokyonight_night.omp.json
│   ├── ruff/
│   │   └── ruff.toml
│   ├── zed/
│   │   ├── keymap.json
│   │   └── settings.json
│   └── zsh/
│       ├── .zshenv
│       └── .zshrc
└── install.sh
```

## Setup

Clone the repository and run the installation script (for Ubuntu/Debian-based distributions):

```bash
git clone git@github.com:LucasKiraly/dotfiles.git
cd dotfiles
./install.sh
```

The script is idempotent and handles:

- Installing system packages, apps (`ghostty`, `zed`, `oh-my-posh`, `uv`, `ruff`, `ty`, `npx`), and fonts (`JetBrains Mono`, `IBM Plex Sans`, and `JetBrainsMono Nerd Font`).
- Creating the required directories and symlinks under `~` and `~/.config`.
- Rebuilding the `bat` theme cache and setting `zsh` as the default shell.
