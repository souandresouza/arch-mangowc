#!/usr/bin/env bash
set -euo pipefail

# Instala os pacotes do sistema (pacman + AUR) a partir das listas do repo.
# Uso:
#   ./install-packages.sh            # interativo
#   ./install-packages.sh --noconfirm

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACMAN_LIST="$REPO_DIR/lista_pacman.txt"
AUR_LIST="$REPO_DIR/lista_aur.txt"
NOCONFIRM=0

for arg in "$@"; do
  case "$arg" in
    --noconfirm) NOCONFIRM=1 ;;
    -h|--help)
      sed -n '1,12p' "$0"
      exit 0
      ;;
    *)
      echo "Argumento desconhecido: $arg" >&2
      exit 1
      ;;
  esac
done

if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
  echo "Não execute como root. O script usa sudo quando necessário." >&2
  exit 1
fi

for f in "$PACMAN_LIST" "$AUR_LIST"; do
  if [[ ! -f "$f" ]]; then
    echo "Lista não encontrada: $f" >&2
    exit 1
  fi
done

need_cmd() { command -v "$1" >/dev/null 2>&1; }

read_list() {
  # remove comentários e linhas vazias
  grep -vE '^\s*(#|$)' "$1" | sed 's/[[:space:]]*$//'
}

mapfile -t PACMAN_PKGS < <(read_list "$PACMAN_LIST")
mapfile -t AUR_PKGS < <(read_list "$AUR_LIST")

PACMAN_FLAGS=(--needed)
YAY_FLAGS=(--needed)
if [[ "$NOCONFIRM" -eq 1 ]]; then
  PACMAN_FLAGS+=(--noconfirm)
  YAY_FLAGS+=(--noconfirm)
fi

echo "==> Atualizando base do sistema (pacman)..."
sudo pacman -Syu "${PACMAN_FLAGS[@]}"

echo "==> Instalando pacotes pacman (${#PACMAN_PKGS[@]})..."
if [[ ${#PACMAN_PKGS[@]} -gt 0 ]]; then
  sudo pacman -S "${PACMAN_FLAGS[@]}" "${PACMAN_PKGS[@]}"
fi

# Garante um helper AUR (yay) para instalar a lista AUR.
AUR_HELPER=""
if need_cmd yay; then
  AUR_HELPER="yay"
elif need_cmd paru; then
  AUR_HELPER="paru"
fi

if [[ -z "$AUR_HELPER" ]]; then
  echo "==> Nenhum helper AUR encontrado. Instalando yay (bootstrap)..."
  if ! need_cmd git || ! need_cmd makepkg; then
    echo "git/base-devel são necessários para compilar o yay." >&2
    echo "Instale antes: sudo pacman -S --needed base-devel git" >&2
    exit 1
  fi
  tmp="$(mktemp -d)"
  trap 'rm -rf "${tmp:-}"' EXIT
  git clone https://aur.archlinux.org/yay.git "$tmp/yay"
  (cd "$tmp/yay" && makepkg -si ${NOCONFIRM:+--noconfirm})
  rm -rf "$tmp"
  trap - EXIT
  AUR_HELPER="yay"
fi

echo "==> Instalando pacotes AUR (${#AUR_PKGS[@]}) com $AUR_HELPER..."
if [[ ${#AUR_PKGS[@]} -gt 0 ]]; then
  # evita tentar reinstalar o próprio helper de forma redundante
  FILTERED_AUR=()
  for p in "${AUR_PKGS[@]}"; do
    if [[ "$p" == "yay" && "$AUR_HELPER" == "yay" ]] && need_cmd yay; then
      continue
    fi
    FILTERED_AUR+=("$p")
  done
  if [[ ${#FILTERED_AUR[@]} -gt 0 ]]; then
    "$AUR_HELPER" -S "${YAY_FLAGS[@]}" "${FILTERED_AUR[@]}"
  fi
fi

echo "==> Concluído."
echo "    Pacman: ${#PACMAN_PKGS[@]} pacote(s) da lista"
echo "    AUR:    ${#AUR_PKGS[@]} pacote(s) da lista"
