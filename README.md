# Ghostty + zsh config

Moja konfiguracja terminala [Ghostty](https://ghostty.org) i powłoki zsh (macOS) razem ze wszystkim, czego potrzebuje:

| Co | Gdzie w repo | Dokąd trafia |
|---|---|---|
| Config Ghostty | `ghostty/config` | `~/.config/ghostty/config` |
| Shadery GLSL (efekty tła i kursora) | `ghostty/shaders/` | `~/.config/ghostty/shaders/` |
| Config fastfetch (info o systemie przy starcie) | `fastfetch/config.jsonc` | `~/.config/fastfetch/config.jsonc` |
| Config zsh (oh-my-zsh, wtyczki, fzf, atuin, zoxide) | `zsh/zshrc` | `~/.zshrc` |
| Szablon na własne ustawienia zsh | `zsh/zshrc.local.example` | `~/.zshrc.local` (tylko jeśli go nie ma) |
| Config atuin + motywy Catppuccin | `atuin/` | `~/.config/atuin/` |

Testowane na Ghostty 1.4.0, atuin 18, zoxide 0.10, fzf 0.74.

## Najważniejsze ustawienia

### Ghostty
- **Font:** Fira Code 14 pt, styl Retina, warianty `ss05, ss03, cv02`
- **Motyw:** Catppuccin Mocha (wbudowany w Ghostty, nic nie trzeba pobierać)
- **Okno:** przezroczystość 0.8 z blurem, kursor `bar` (bez migania)
- **Shadery:** `cursor_blaze_tapered.glsl` (smuga za kursorem) + `singularity.glsl` (animowane tło)
- **Inne:** copy-on-select, ukrywanie myszy przy pisaniu, lewy Option działa jak Alt, `Cmd+←/→` skacze na początek/koniec linii, `Alt+←/→` skacze po słowach, `Cmd+Backspace` kasuje linię
- **Skróty:** `Ctrl+A` `R` przeładowanie configu, `Ctrl+A` `T` paleta komend, `Shift+Enter` nowa linia bez wysyłania (np. w Claude Code)

### zsh
- **[oh-my-zsh](https://ohmyz.sh)** z motywem `robbyrussell`, poprawianiem literówek w komendach i datami w `history`
- **Wtyczki:**
  - [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) — szara podpowiedź z historii, `→` akceptuje
  - [fast-syntax-highlighting](https://github.com/zdharma-continuum/fast-syntax-highlighting) — kolorowanie składni (czerwone = komenda nie istnieje)
  - [zsh-autocomplete](https://github.com/marlonrichert/zsh-autocomplete) — lista podpowiedzi na żywo podczas pisania
  - `git` (aliasy typu `gst`, `gco`, `gaa`…), `colored-man-pages`, `themes`
- **[atuin](https://atuin.sh)** — historia komend w bazie, `Ctrl+R` otwiera wyszukiwarkę (styl compact, Enter od razu wykonuje, motyw Catppuccin Mocha Mauve)
- **[fzf](https://github.com/junegunn/fzf)** — `Ctrl+T` wyszukiwanie plików, `Alt+C` przejście do katalogu; kolory Catppuccin Mocha
- **[zoxide](https://github.com/ajeetdsouza/zoxide)** — `z nazwa` skacze do często używanego katalogu (`zi` interaktywnie)
- **fastfetch** przy otwarciu nowego okna Ghostty
- Aliasy: `python` → `python3`, `pip` → `pip3`

## Instalacja (automatyczna)

Wymaga [Homebrew](https://brew.sh). Skrypt doinstaluje brakujące rzeczy: Ghostty, Fira Code, fastfetch, fzf, atuin, zoxide, oh-my-zsh i wtyczki zsh.

```bash
git clone https://github.com/Goodgulf-PL/ghostty-config.git ~/ghostty-config
cd ~/ghostty-config
./install.sh
```

Tylko Ghostty, bez ruszania zsh:

```bash
./install.sh --no-zsh
```

Skrypt **nie nadpisuje** niczego bez kopii: istniejące pliki zmienia na `*.bak-<data>`.

Po instalacji:
1. Uruchom ponownie Ghostty (albo przeładuj config: `Cmd+Shift+,`).
2. Jeśli miałeś coś własnego w starym `~/.zshrc` (np. PATH, aliasy, zmienne), przenieś to z backupu `~/.zshrc.bak-<data>` do **`~/.zshrc.local`**. Ten plik ładuje się na końcu i skrypt nigdy go nie nadpisuje.
3. Zaimportuj dotychczasową historię komend do atuin:
   ```bash
   atuin import auto
   ```

## Instalacja (ręczna)

```bash
brew install --cask ghostty font-fira-code
brew install fastfetch fzf atuin zoxide

# Ghostty + fastfetch
mkdir -p ~/.config/ghostty ~/.config/fastfetch ~/.config/atuin
cp ghostty/config ~/.config/ghostty/config
cp -R ghostty/shaders ~/.config/ghostty/
cp fastfetch/config.jsonc ~/.config/fastfetch/config.jsonc

# oh-my-zsh + wtyczki
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
ZC=~/.oh-my-zsh/custom/plugins
git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions.git $ZC/zsh-autosuggestions
git clone --depth 1 https://github.com/zdharma-continuum/fast-syntax-highlighting.git $ZC/fast-syntax-highlighting
git clone --depth 1 https://github.com/marlonrichert/zsh-autocomplete.git $ZC/zsh-autocomplete

# zsh + atuin
cp ~/.zshrc ~/.zshrc.bak 2>/dev/null; cp zsh/zshrc ~/.zshrc
cp -n zsh/zshrc.local.example ~/.zshrc.local
cp -R atuin/* ~/.config/atuin/
```

> **Uwaga (macOS):** jeśli istnieje plik
> `~/Library/Application Support/com.mitchellh.ghostty/config`, Ghostty wczyta go **po**
> `~/.config/ghostty/config` i jego ustawienia wygrają. Usuń go albo przenieś.

Sprawdzenie, czy config Ghostty jest poprawny:

```bash
ghostty +validate-config
```

## Personalizacja

- **Własne ustawienia zsh:** zawsze w `~/.zshrc.local`, nie w `~/.zshrc`. Wtedy ponowne `./install.sh` (np. po `git pull`) niczego nie zgubi.
- **Inny shader:** w `~/.config/ghostty/config` zmień linie `custom-shader = ...` na dowolny plik z `shaders/`
  (najlepiej po prostu przetestować kilka). Usuń obie linie, jeśli efekty przeszkadzają albo zjadają baterię.
- **Inny motyw Ghostty:** `ghostty +list-themes`, potem `theme = <nazwa>`.
- **Inny motyw zsh:** `lstheme` pokazuje listę, `theme <nazwa>` przełącza na próbę; na stałe zmień `ZSH_THEME` w `~/.zshrc`.
- **Inny kolor atuin:** w `~/.config/atuin/config.toml` zmień `[theme] name` na jeden z plików w `~/.config/atuin/themes/`.
- **Logo w fastfetch:** domyślnie logo systemu. Własny obrazek: w `fastfetch/config.jsonc` ustaw w `logo` `"type": "kitty-icat"` i `"source": "~/ścieżka/do/obrazka.png"`.
- **Synchronizacja historii atuin między komputerami** jest opcjonalna i wymaga własnego konta: `atuin register` / `atuin login`. Klucz atuin (`~/.local/share/atuin/key`) jest prywatny, nie wrzucaj go do żadnego repo.
- Pełna lista opcji Ghostty: `ghostty +show-config --default --docs` albo https://ghostty.org/docs/config/reference

## Źródła

- Shadery pochodzą głównie z [hackr-sh/ghostty-shaders](https://github.com/hackr-sh/ghostty-shaders)
  i Shadertoy; autorzy i licencje są w nagłówkach poszczególnych plików `.glsl`.
- Motywy atuin: [catppuccin/atuin](https://github.com/catppuccin/atuin).
