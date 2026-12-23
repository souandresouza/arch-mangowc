#!/usr/bin/env bash
# Alterna o modo Não Perturbe do mako (dnd).
set -u

if ! command -v makoctl >/dev/null 2>&1; then
    exit 0
fi

# Toggle do modo do-not-disturb (definido em ~/.config/mako/config)
makoctl mode -t do-not-disturb >/dev/null 2>&1 || true
