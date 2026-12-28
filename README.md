# arch-mangowc

Backup da minha configuração do **Arch Linux** com o compositor **MangoWC / MangoWM** (Wayland), espelhando os diretórios em uso em `~/.config/`.

## Ambiente

- **Login:** `greetd` + `tuigreet`, iniciando `mango` direto na sessão Wayland
  (`/etc/greetd/config.toml`: `command = "tuigreet --cmd mango --time --remember --remember-session"`)
- **Compositor:** MangoWM (`mangowm`), configurado em `.config/mango/`
- **Barra:** Waybar · **Launcher:** Fuzzel · **Notificações:** Mako (DND via `SUPER+k`)
- **Tema:** pywal + `~/.config/scripts/run-scripts.sh` gera as paletas a partir do wallpaper

## Conteúdo

- `mango/` — configuração do MangoWC (binds, regras, monitores, tema, env, scripts)
- `waybar/` — barra
- `fuzzel/` — launcher (`keyboard-focus=exclusive`, cores geradas por `scripts/colors/fuzzel-colors.sh`)
- `kitty/` — terminal
- `mako/` — notificações
- `swaylock/`, `swayidle/` — bloqueio e idle
- `cava/` — visualizador de áudio
- `fastfetch/` — fetch
- `mpv/`, `zathura/` — players/leitor de PDF
- `scripts/` — scripts auxiliares do ambiente (wallpaper, cores, screenshot, gravação, agenda, áudio, etc.)
- `wallpapers/` — papéis de parede usados na configuração

## Uso

### 1) Instalar pacotes (pacman + AUR)

Em um Arch mínimo, com rede e `sudo` configurados:

```bash
git clone git@github.com:souandresouza/arch-mangowc.git ~/arch-mangowc
cd ~/arch-mangowc
./install-packages.sh          # ou --noconfirm
```

O script lê `lista_pacman.txt` e `lista_aur.txt`, faz `pacman -Syu`, instala os pacotes oficiais e depois os do AUR (usa `yay`/`paru`; se nenhum existir, faz bootstrap do `yay`).

### 2) Copiar a config para `~/.config`

```bash
./install-config.sh            # cria backup do que já existir em ~/.config
# exemplos:
./install-config.sh --only mango waybar scripts fuzzel kitty
./install-config.sh --no-backup
```

O script cria os diretórios necessários (`cava`, `fastfetch`, `fuzzel`, `kitty`, `mako`, `mango`, `scripts`, etc.) e copia o conteúdo de `.config/`.

> Revise antes de aplicar: `mango/monitor.toml` e `mango/theme.toml`/arquivos `colors-*` são gerados/específicos desta máquina. Para regenerar a paleta do wallpaper atual: `~/.config/scripts/run-scripts.sh`.
