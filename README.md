# arch-mangowc

Backup da minha configuração do Arch Linux com o compositor **MangoWC** (Wayland).

## Conteúdo

Este repositório espelha as configurações em uso em `~/.config/` para os componentes do ambiente:

- `mango/` — configuração do MangoWC (binds, regras, monitores, tema, env, scripts)
- `waybar/` — barra
- `fuzzel/` — launcher
- `kitty/` — terminal
- `mako/` — notificações
- `swaync/` — central de notificações
- `swaylock/` — lockscreen
- `cava/` — visualizador de áudio
- `fastfetch/` — fetch
- `zathura/` — leitor de PDF
- `scripts/` — scripts auxiliares do ambiente
- `wallpapers/` — papéis de parede usados na configuração

## Uso

Copie (ou faça symlink) dos diretórios desejados para `~/.config/`.

```bash
# exemplo: sincronizar tudo para o sistema
rsync -av .config/ ~/.config/
```

> Revise antes de aplicar: alguns arquivos (ex.: `monitor.toml`, temas/cores gerados) são específicos desta máquina.
