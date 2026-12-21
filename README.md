# Dotfiles

Minimal dev environment setup for tmux and Neovim.

## Install

Fresh machine (installs git, tmux, Neovim 0.11+, ripgrep, fd and links configs):

```bash
# auto-detects mode: macOS = laptop, Linux = server
curl -fsSL https://raw.githubusercontent.com/mohamad-tohidi/dotfiles/main/install.sh | sh

# or force a mode
curl -fsSL https://raw.githubusercontent.com/mohamad-tohidi/dotfiles/main/install.sh | sh -s -- server
```

Clones to `~/dotfiles` (override with `DOTFILES_DIR`), symlinks `~/.config/nvim` and `~/.tmux.conf`, and pre-installs LazyVim plugins.

## tmux

Prefix: `Ctrl+a` on laptop, `Ctrl+b` on server. Mode is stored in `~/.tmux-server` (created/removed by the installer); reload with `tmux source-file ~/.tmux.conf`.

| Keybind    | Action              |
|------------|---------------------|
| `<leader>o` | Open floating opencode |
| `<leader>t` | Open floating terminal |

- Minimal status bar — no noise, just what matters

## Shell

- `c` → `clear` (bash on server, zsh on laptop)
- `Ctrl+R` → fuzzy history search via `fzf`

## Neovim

Built on top of [LazyVim](https://lazyvim.org).

- Minimal status bar
- [ty](https://github.com/astral-sh/ty) — Astral type checker
- [uv](https://github.com/astral-sh/uv) — Astral venv manager
- Floating scratch pad
