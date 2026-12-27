#!/bin/sh
# ~/.config/scripts/colors/fuzzel-colors.sh
# Gera ~/.config/fuzzel/colors-fuzzel.ini a partir da paleta do wallpaper (pywal).
# Chamado pelo run-scripts.sh.

COLORS_FILE="$HOME/.cache/wal/colors.css"
FUZZEL_FILE="$HOME/.config/fuzzel/colors-fuzzel.ini"

if [ ! -f "$COLORS_FILE" ]; then
    echo "ERRO: sem paleta em $COLORS_FILE" >&2
    echo "Gere com: ~/.config/scripts/run-scripts.sh" >&2
    exit 1
fi

extract_color() {
    grep -- "--color$1:" "$COLORS_FILE" | head -1 | awk -F': ' '{print $2}' | tr -d '; '
}

background=$(grep -- "--background:" "$COLORS_FILE" | head -1 | awk -F': ' '{print $2}' | tr -d '; ')
foreground=$(grep -- "--foreground:" "$COLORS_FILE" | head -1 | awk -F': ' '{print $2}' | tr -d '; ')
color4=$(extract_color 4)
color8=$(extract_color 8)
color14=$(extract_color 14)

clean_color() {
    echo "$1" | tr -d '# '
}

if [ -z "$background" ] || [ -z "$foreground" ] || [ -z "$color4" ]; then
    echo "ERRO: a paleta em $COLORS_FILE não tem cores utilizáveis." >&2
    exit 1
fi

bg=$(clean_color "$background")
fg=$(clean_color "$foreground")
dim=$(clean_color "$color8")
accent=$(clean_color "$color4")
match=$(clean_color "$color14")

mkdir -p "$(dirname "$FUZZEL_FILE")"

cat > "$FUZZEL_FILE" << EOF
# Gerado por ~/.config/scripts/colors/fuzzel-colors.sh a partir do wallpaper.
# NÃO EDITE MANUALMENTE — rode ~/.config/scripts/run-scripts.sh.

[colors]
background=${bg}ff
prompt=${fg}ff
text=${fg}ff
placeholder=${dim}ff
input=${fg}ff
match=${match}ff
selection=${accent}ff
selection-text=${bg}ff
selection-match=${match}ff
border=${accent}ff
EOF

echo "✅ Cores do fuzzel atualizadas com base no wallpaper atual"
