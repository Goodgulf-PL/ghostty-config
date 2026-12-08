# Ghostty config

Moja konfiguracja terminala [Ghostty](https://ghostty.org) (macOS) razem ze wszystkim, czego potrzebuje:

| Co | Gdzie w repo | Dokąd trafia |
|---|---|---|
| Config Ghostty | `ghostty/config` | `~/.config/ghostty/config` |
| Shadery GLSL (efekty tła i kursora) | `ghostty/shaders/` | `~/.config/ghostty/shaders/` |
| Config fastfetch (info o systemie przy starcie) | `fastfetch/config.jsonc` | `~/.config/fastfetch/config.jsonc` |
| Snippet do zsh (odpala fastfetch tylko w Ghostty) | `zsh/ghostty.zsh` | dopisywany do `~/.zshrc` |

Testowane na Ghostty 1.4.0.

## Najważniejsze ustawienia

- **Font:** Fira Code 14 pt, styl Retina, ligatury/warianty `ss05, ss03, cv02`
- **Motyw:** Catppuccin Mocha (wbudowany w Ghostty, nic nie trzeba pobierać)
- **Okno:** przezroczystość 0.8 z blurem, przezroczysty pasek tytułu, kursor `bar`
- **Shadery:** `cursor_blaze_tapered.glsl` (smuga za kursorem) + `singularity.glsl` (animowane tło)
- **Inne:** copy-on-select, lewy Option działa jak Alt, `Cmd+←/→` skacze na początek/koniec linii, `Alt+←/→` skacze po słowach, `Cmd+Backspace` kasuje linię

## Instalacja (automatyczna)

Wymaga [Homebrew](https://brew.sh) (skrypt doinstaluje Ghostty, Fira Code i fastfetch, jeśli ich nie ma).

```bash
git clone https://github.com/Goodgulf-PL/ghostty-config.git ~/ghostty-config
cd ~/ghostty-config
./install.sh
```

Skrypt **nie nadpisuje** niczego bez kopii: istniejące pliki zmienia na `*.bak-<data>`.
Potem uruchom ponownie Ghostty albo przeładuj config skrótem `Cmd+Shift+,`.

## Instalacja (ręczna)

```bash
brew install --cask ghostty font-fira-code
brew install fastfetch            # opcjonalnie

mkdir -p ~/.config/ghostty ~/.config/fastfetch
cp ghostty/config ~/.config/ghostty/config
cp -R ghostty/shaders ~/.config/ghostty/
cp fastfetch/config.jsonc ~/.config/fastfetch/config.jsonc
cat zsh/ghostty.zsh >> ~/.zshrc  # opcjonalnie
```

> **Uwaga (macOS):** jeśli istnieje plik
> `~/Library/Application Support/com.mitchellh.ghostty/config`, Ghostty wczyta go **po**
> `~/.config/ghostty/config` i jego ustawienia wygrają. Usuń go albo przenieś.

Sprawdzenie, czy config jest poprawny:

```bash
ghostty +validate-config
```

## Personalizacja

- **Inny shader:** w `~/.config/ghostty/config` zmień linie `custom-shader = ...` na dowolny plik z `shaders/`
  (najlepiej po prostu przetestować kilka). Usuń obie linie, jeśli efekty przeszkadzają albo zjadają baterię.
- **Inny motyw:** `ghostty +list-themes`, potem `theme = <nazwa>`.
- **Logo w fastfetch:** domyślnie logo systemu. Własny obrazek: w `fastfetch/config.jsonc` ustaw w `logo` `"type": "kitty-icat"` i `"source": "~/ścieżka/do/obrazka.png"`.
- Pełna lista opcji: `ghostty +show-config --default --docs` albo https://ghostty.org/docs/config/reference

## Źródła

Shadery pochodzą głównie z [hackr-sh/ghostty-shaders](https://github.com/hackr-sh/ghostty-shaders)
i Shadertoy; autorzy i licencje są w nagłówkach poszczególnych plików `.glsl`.
