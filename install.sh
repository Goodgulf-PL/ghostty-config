#!/usr/bin/env bash
# Instaluje konfigurację Ghostty (+ shadery, font, fastfetch) na macOS.
# Istniejące pliki są backupowane z sufiksem .bak-<data>.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
GHOSTTY_DIR="$HOME/.config/ghostty"
FASTFETCH_DIR="$HOME/.config/fastfetch"
APP_SUPPORT_CFG="$HOME/Library/Application Support/com.mitchellh.ghostty/config"
STAMP="$(date +%Y%m%d-%H%M%S)"

backup() {
  if [ -e "$1" ] || [ -L "$1" ]; then
    mv "$1" "$1.bak-$STAMP"
    echo "  backup: $1 -> $1.bak-$STAMP"
  fi
}

echo "==> Zależności (Homebrew)"
if command -v brew >/dev/null 2>&1; then
  brew list --cask ghostty >/dev/null 2>&1 || brew install --cask ghostty
  brew list --cask font-fira-code >/dev/null 2>&1 || brew install --cask font-fira-code
  brew list fastfetch >/dev/null 2>&1 || brew install fastfetch
else
  echo "  Brak Homebrew — zainstaluj ręcznie: Ghostty, font Fira Code, fastfetch (opcjonalnie)."
fi

echo "==> Ghostty"
mkdir -p "$GHOSTTY_DIR"
backup "$GHOSTTY_DIR/config"
backup "$GHOSTTY_DIR/shaders"
cp "$REPO_DIR/ghostty/config" "$GHOSTTY_DIR/config"
cp -R "$REPO_DIR/ghostty/shaders" "$GHOSTTY_DIR/shaders"

# Na macOS Ghostty czyta też config z Application Support i on nadpisuje ~/.config.
if [ -f "$APP_SUPPORT_CFG" ] && [ ! -L "$APP_SUPPORT_CFG" ]; then
  backup "$APP_SUPPORT_CFG"
fi

echo "==> fastfetch"
mkdir -p "$FASTFETCH_DIR"
backup "$FASTFETCH_DIR/config.jsonc"
cp "$REPO_DIR/fastfetch/config.jsonc" "$FASTFETCH_DIR/config.jsonc"

echo "==> zsh"
SNIPPET_MARK="# ghostty-config: fastfetch on start"
if [ -f "$HOME/.zshrc" ] && grep -qF "$SNIPPET_MARK" "$HOME/.zshrc"; then
  echo "  snippet już jest w ~/.zshrc"
else
  { echo; cat "$REPO_DIR/zsh/ghostty.zsh"; } >> "$HOME/.zshrc"
  echo "  dodano snippet do ~/.zshrc"
fi

echo
echo "Gotowe. Uruchom ponownie Ghostty (albo Cmd+Shift+, żeby przeładować config)."
