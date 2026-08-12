#!/usr/bin/env bash
# Funciones compartidas por los guiones de instalacion.

rojo()  { printf '\033[1;31m%s\033[0m\n' "$*"; }
verde() { printf '\033[1;32m%s\033[0m\n' "$*"; }
aviso() { printf '\033[1;33m%s\033[0m\n' "$*"; }
azul()  { printf '\033[1;34m==> %s\033[0m\n' "$*"; }
morir() { rojo "ERROR: $*"; exit 1; }

# Extrae de una imagen ISO. Prefiere 7z; si no esta, tira de bsdtar.
extraer_iso() {
  local iso="$1" destino="$2"
  if command -v 7z >/dev/null; then
    7z x -y -bd -o"$destino" "$iso" >/dev/null
  elif command -v bsdtar >/dev/null; then
    mkdir -p "$destino" && bsdtar -xf "$iso" -C "$destino"
  else
    return 1
  fi
}
