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

Copie os diretórios desejados para `~/.config/`:

```bash
rsync -av .config/ ~/.config/
```

> Revise antes de aplicar: `mango/monitor.toml`, `mango/theme.toml` e os arquivos `colors-*` são gerados/específicos desta máquina. Para regenerar a paleta do wallpaper atual: `~/.config/scripts/run-scripts.sh`.
