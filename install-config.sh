#!/usr/bin/env bash
set -euo pipefail

# Copia a config do repo para ~/.config, criando os diretórios necessários.
# Por padrão cria backup do que já existir antes de sobrescrever.
# Uso:
#   ./install-config.sh            # copia tudo de .config/
#   ./install-config.sh --no-backup
#   ./install-config.sh --only mango waybar scripts fuzzel kitty

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SRC="$REPO_DIR/.config"
DEST="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP=1
ONLY=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --no-backup) BACKUP=0; shift ;;
    --dest) DEST="$2"; shift 2 ;;
    --only)
      shift
      while [[ $# -gt 0 && "$1" != --* ]]; do
        ONLY+=("$1"); shift
      done
      ;;
    -h|--help)
      sed -n '1,14p' "$0"
      exit 0
      ;;
    *)
      echo "Argumento desconhecido: $1" >&2
      exit 1
      ;;
  esac
done

if [[ ! -d "$SRC" ]]; then
  echo "Diretório fonte não encontrado: $SRC" >&2
  exit 1
fi

mkdir -p "$DEST"

timestamp="$(date +%Y%m%d_%H%M%S)"
backup_root="$DEST/.backup-arch-mangowc-$timestamp"

# Monta lista de itens a copiar
ITEMS=()
if [[ ${#ONLY[@]} -gt 0 ]]; then
  for name in "${ONLY[@]}"; do
    name="${name%/}"
    if [[ -e "$SRC/$name" ]]; then
      ITEMS+=("$name")
    else
      echo "Aviso: '$name' não existe em $SRC (ignorado)." >&2
    fi
  done
else
  while IFS= read -r -d '' path; do
    ITEMS+=("$(basename "$path")")
  done < <(find "$SRC" -mindepth 1 -maxdepth 1 -print0 | sort -z)
fi

if [[ ${#ITEMS[@]} -eq 0 ]]; then
  echo "Nada para copiar." >&2
  exit 1
fi

echo "==> Destino: $DEST"
echo "==> Itens: ${ITEMS[*]}"

for name in "${ITEMS[@]}"; do
  src_path="$SRC/$name"
  dest_path="$DEST/$name"

  if [[ "$BACKUP" -eq 1 && -e "$dest_path" ]]; then
    mkdir -p "$backup_root"
    cp -a "$dest_path" "$backup_root/"
    echo "  backup: $dest_path -> $backup_root/$name"
  fi

  mkdir -p "$(dirname "$dest_path")"
  if [[ -d "$src_path" ]]; then
    mkdir -p "$dest_path"
    cp -a "$src_path/." "$dest_path/"
  else
    cp -a "$src_path" "$dest_path"
  fi
  echo "  copiado: $name"
done

# Garante executável dos scripts
if [[ -d "$DEST/scripts" ]]; then
  chmod +x "$DEST/scripts/"*.sh 2>/dev/null || true
  chmod +x "$DEST/scripts/colors/"*.sh 2>/dev/null || true
  chmod +x "$DEST/scripts/"*.py 2>/dev/null || true
fi
if [[ -d "$DEST/mango/scripts" ]]; then
  chmod +x "$DEST/mango/scripts/"*.sh 2>/dev/null || true
fi

echo "==> Concluído."
if [[ "$BACKUP" -eq 1 && -d "$backup_root" ]]; then
  echo "    Backup em: $backup_root"
else
  echo "    Backup: desativado / não necessário"
fi
echo "    Revise: mango/monitor.toml, mango/theme.toml e arquivos colors-* (específicos da máquina)."
