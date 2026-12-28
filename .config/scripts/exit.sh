#!/usr/bin/env bash
# Menu de saída/bloqueio via fuzzel (Wayland).

set -euo pipefail

lock_cmd="$HOME/.config/scripts/lock.sh"

# Opções do fuzzel em modo dmenu
conf=(-d --no-sort --match-mode=exact)
options="🔒  Bloquear
⏸  Suspender
⏏  Sair
🔄  Reiniciar
⏻  Desligar"

sel_option=$(printf '%s\n' "$options" | fuzzel "${conf[@]}" -l 5 -p "Seleciona uma opção:" || true)

if [[ -n ${sel_option:-} ]]; then
    action=$(echo "$sel_option" | awk '{print $NF}')

    confirm=$(printf '%s\n' "Não - cancelar" "Sim - confirmar" | \
        fuzzel "${conf[@]}" -l 2 -p "Confirmar $action ?" || true)
    confirm=$(echo "$confirm" | awk '{print $1}')

    if [[ ${confirm:-} == "Sim" ]]; then
        case $action in
            "Bloquear")
                "$lock_cmd"
                ;;
            "Suspender")
                loginctl suspend
                ;;
            "Sair")
                # Encerra o compositor atual de forma limpa.
                if command -v mmsg >/dev/null 2>&1 && pgrep -x mango >/dev/null 2>&1; then
                    mmsg dispatch quit
                elif [[ -n ${SWAYSOCK:-} ]]; then
                    swaymsg exit
                else
                    loginctl terminate-session "${XDG_SESSION_ID:-}"
                fi
                ;;
            "Reiniciar")
                systemctl reboot
                ;;
            "Desligar")
                systemctl poweroff
                ;;
        esac
    fi
fi

exit 0
