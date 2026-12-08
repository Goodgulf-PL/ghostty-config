#!/usr/bin/env bash
# Instaluje konfigurację Ghostty + zsh (oh-my-zsh, wtyczki, fzf, atuin, zoxide, fastfetch) na macOS.
# Istniejące pliki są backupowane z sufiksem .bak-<data>.
#
#   ./install.sh            wszystko
#   ./install.sh --no-zsh   tylko Ghostty + fastfetch (bez ruszania ~/.zshrc)
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
WITH_ZSH=1
[ "${1:-}" = "--no-zsh" ] && WITH_ZSH=0

GHOSTTY_DIR="$HOME/.config/ghostty"
APP_SUPPORT_CFG="$HOME/Library/Application Support/com.mitchellh.ghostty/config"
FASTFETCH_DIR="$HOME/.config/fastfetch"
ATUIN_DIR="$HOME/.config/atuin"
ZSH_DIR="$HOME/.oh-my-zsh"
ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$ZSH_DIR/custom}"

# backup <cel> [plik-z-repo] — przenosi istniejący <cel> do <cel>.bak-<data>.
# Pomija, jeśli <cel> jest identyczny z tym, co zaraz zostanie skopiowane.
# Nigdy nie nadpisuje wcześniejszego backupu.
backup() {
  local target="$1" src="${2:-}"
  [ -e "$target" ] || [ -L "$target" ] || return 0
  if [ -n "$src" ] && diff -rq "$src" "$target" >/dev/null 2>&1; then
    return 0
  fi
  local dest="$target.bak-$STAMP" n=1
  while [ -e "$dest" ] || [ -L "$dest" ]; do dest="$target.bak-$STAMP.$n"; n=$((n + 1)); done
  mv "$target" "$dest"
  echo "  backup: $target -> $dest"
}

echo "==> Programy (Homebrew)"
if command -v brew >/dev/null 2>&1; then
  for cask in ghostty font-fira-code; do
    brew list --cask "$cask" >/dev/null 2>&1 || brew install --cask "$cask"
  done
  formulas=(fastfetch)
  [ "$WITH_ZSH" = 1 ] && formulas+=(fzf atuin zoxide)
  for f in "${formulas[@]}"; do
    brew list --formula "$f" >/dev/null 2>&1 || brew install "$f"
  done
else
  echo "  Brak Homebrew (https://brew.sh) — zainstaluj ręcznie: Ghostty, font Fira Code, fastfetch, fzf, atuin, zoxide."
fi

echo "==> Ghostty"
mkdir -p "$GHOSTTY_DIR"
backup "$GHOSTTY_DIR/config" "$REPO_DIR/ghostty/config"
backup "$GHOSTTY_DIR/shaders" "$REPO_DIR/ghostty/shaders"
rm -rf "$GHOSTTY_DIR/shaders"  # identyczny z repo albo już w backupie
cp "$REPO_DIR/ghostty/config" "$GHOSTTY_DIR/config"
cp -R "$REPO_DIR/ghostty/shaders" "$GHOSTTY_DIR/shaders"
# Na macOS Ghostty czyta też config z Application Support i on wygrywa z ~/.config.
if [ -f "$APP_SUPPORT_CFG" ] && [ ! -L "$APP_SUPPORT_CFG" ]; then
  backup "$APP_SUPPORT_CFG"
fi

echo "==> fastfetch"
mkdir -p "$FASTFETCH_DIR"
backup "$FASTFETCH_DIR/config.jsonc" "$REPO_DIR/fastfetch/config.jsonc"
cp "$REPO_DIR/fastfetch/config.jsonc" "$FASTFETCH_DIR/config.jsonc"

if [ "$WITH_ZSH" = 1 ]; then
  echo "==> oh-my-zsh"
  if [ -d "$ZSH_DIR" ]; then
    echo "  już zainstalowany"
  else
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
      "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  fi

  echo "==> wtyczki zsh"
  clone_plugin() {
    local name="$1" url="$2" dest="$ZSH_CUSTOM_DIR/plugins/$1"
    if [ -d "$dest" ]; then
      echo "  $name: już jest"
    else
      git clone --depth 1 "$url" "$dest"
    fi
  }
  clone_plugin zsh-autosuggestions      https://github.com/zsh-users/zsh-autosuggestions.git
  clone_plugin fast-syntax-highlighting https://github.com/zdharma-continuum/fast-syntax-highlighting.git
  clone_plugin zsh-autocomplete         https://github.com/marlonrichert/zsh-autocomplete.git

  echo "==> ~/.zshrc"
  backup "$HOME/.zshrc" "$REPO_DIR/zsh/zshrc"
  cp "$REPO_DIR/zsh/zshrc" "$HOME/.zshrc"
  [ -f "$HOME/.zshrc.local" ] || cp "$REPO_DIR/zsh/zshrc.local.example" "$HOME/.zshrc.local"

  # Homebrew w PATH dla powłok logowania (jeśli jeszcze go tam nie ma)
  if [ -x /opt/homebrew/bin/brew ] && ! grep -qs 'brew shellenv' "$HOME/.zprofile"; then
    echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
    echo "  dodano brew shellenv do ~/.zprofile"
  fi

  echo "==> atuin"
  mkdir -p "$ATUIN_DIR"
  backup "$ATUIN_DIR/config.toml" "$REPO_DIR/atuin/config.toml"
  cp "$REPO_DIR/atuin/config.toml" "$ATUIN_DIR/config.toml"
  mkdir -p "$ATUIN_DIR/themes"
  cp "$REPO_DIR"/atuin/themes/*.toml "$ATUIN_DIR/themes/"
fi

echo
echo "Gotowe."
echo " - Uruchom ponownie Ghostty (albo Cmd+Shift+, żeby przeładować config)."
if [ "$WITH_ZSH" = 1 ]; then
  echo " - Jeśli miałeś własne rzeczy w starym ~/.zshrc (backup obok), przenieś je do ~/.zshrc.local."
  echo " - Import dotychczasowej historii do atuin: atuin import auto"
fi
