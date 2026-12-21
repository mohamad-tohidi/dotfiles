#!/bin/sh
# Install dotfiles on a fresh machine.
#   curl -fsSL https://raw.githubusercontent.com/mohamad-tohidi/dotfiles/main/install.sh | sh
#   curl -fsSL ... | sh -s -- laptop|server
# Mode defaults to laptop on macOS, server on Linux.
set -eu

MODE="${1:-}"
if [ -z "$MODE" ]; then
  if [ "$(uname)" = Darwin ]; then MODE=laptop; else MODE=server; fi
fi
case "$MODE" in laptop|server) ;; *) echo "usage: install.sh [laptop|server]" >&2; exit 1 ;; esac

DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
REPO="https://github.com/mohamad-tohidi/dotfiles.git"

SUDO=""
[ "$(id -u)" -eq 0 ] || SUDO="sudo"

if command -v apt-get >/dev/null 2>&1; then
  $SUDO apt-get update -y
  $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y \
    git curl tmux ripgrep fd-find unzip build-essential
  if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then
    $SUDO ln -sf "$(command -v fdfind)" /usr/local/bin/fd
  fi
  # Ubuntu's apt neovim is too old (needs >= 0.11 for vim.lsp.config)
  if ! command -v nvim >/dev/null 2>&1 || ! nvim --version |
    awk 'NR==1{split($2,v,"."); exit !((v[1]+0>0)||(v[2]+0>=11))}'; then
    case "$(uname -m)" in
      x86_64) asset=nvim-linux-x86_64.tar.gz ;;
      aarch64|arm64) asset=nvim-linux-arm64.tar.gz ;;
      *) echo "unsupported arch: $(uname -m)" >&2; exit 1 ;;
    esac
    tmp="$(mktemp -d)"
    curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/$asset" | tar -xz -C "$tmp"
    $SUDO rm -rf /usr/local/nvim
    $SUDO mv "$tmp"/nvim-linux-* /usr/local/nvim
    $SUDO ln -sf /usr/local/nvim/bin/nvim /usr/local/bin/nvim
    rm -rf "$tmp"
  fi
  # upstream fzf (apt version is too old for `eval "$(fzf --bash)"`)
  if ! command -v fzf >/dev/null 2>&1 || ! fzf --bash >/dev/null 2>&1; then
    tag=$(curl -sI https://github.com/junegunn/fzf/releases/latest | tr -d '\r' | sed -n 's#.*/tag/\([^ ]*\)#\1#p' | head -1)
    case "$(uname -m)" in
      x86_64) arch=amd64 ;;
      aarch64|arm64) arch=arm64 ;;
      *) echo "unsupported arch: $(uname -m)" >&2; exit 1 ;;
    esac
    tmp="$(mktemp -d)"
    curl -fsSL "https://github.com/junegunn/fzf/releases/download/$tag/fzf-${tag#v}-linux_$arch.tar.gz" | tar -xz -C "$tmp"
    $SUDO install -m 755 "$tmp/fzf" /usr/local/bin/fzf
    rm -rf "$tmp"
  fi
elif command -v brew >/dev/null 2>&1; then
  brew install git curl tmux neovim ripgrep fd fzf
fi

if [ -d "$DIR/.git" ]; then
  git -C "$DIR" pull --ff-only
else
  git clone "$REPO" "$DIR"
fi

mkdir -p "$HOME/.config"
if [ -e "$HOME/.config/nvim" ] && [ ! -L "$HOME/.config/nvim" ]; then
  rm -rf "$HOME/.config/nvim.bak"
  mv "$HOME/.config/nvim" "$HOME/.config/nvim.bak"
fi
ln -sfn "$DIR/nvim" "$HOME/.config/nvim"
ln -sfn "$DIR/tmux/.tmux.conf" "$HOME/.tmux.conf"

if [ "$MODE" = server ]; then
  touch "$HOME/.tmux-server"
else
  rm -f "$HOME/.tmux-server"
fi

# shell config: c=clear alias + fzf Ctrl-R history
BASHRC="$HOME/.bashrc"
touch "$BASHRC"
if ! grep -qF "$DIR/shell/bashrc" "$BASHRC"; then
  printf '\n[ -f "%s/shell/bashrc" ] && . "%s/shell/bashrc"\n' "$DIR" "$DIR" >> "$BASHRC"
fi

# Pre-install LazyVim plugins so the first launch is ready
nvim --headless "+Lazy! sync" +qa ||
  echo "warning: plugin install failed; run :Lazy sync inside nvim" >&2
