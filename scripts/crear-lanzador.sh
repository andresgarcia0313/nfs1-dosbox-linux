#!/usr/bin/env bash
# Crea el lanzador del menu de aplicaciones y su icono.
#
#   ./crear-lanzador.sh <destino> <raiz-del-repositorio>

set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/comun.sh"

DESTINO="${1:?falta el destino}"; REPO="${2:?falta la raiz}"
APPS="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
ICONOS="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor"

azul "4/4  Lanzador de escritorio"
mkdir -p "$APPS" "$ICONOS/256x256/apps"

# El icono sale del propio CD: NFSICONN.ICO, ampliado a 256.
if command -v convert >/dev/null || command -v magick >/dev/null; then
  ICO="$DESTINO/hd/NFSSE/NFSICONN.ICO"
  [ -f "$ICO" ] || ICO="$REPO/imagenes/icono.png"
  if [ -f "$ICO" ]; then
    { command -v magick >/dev/null && magick "$ICO" -resize 256x256 "$ICONOS/256x256/apps/nfs1se.png"; } \
      || convert "$ICO" -resize 256x256 "$ICONOS/256x256/apps/nfs1se.png"
  fi
fi
[ -f "$ICONOS/256x256/apps/nfs1se.png" ] || cp -f "$REPO/imagenes/icono.png" "$ICONOS/256x256/apps/nfs1se.png" 2>/dev/null

cat > "$APPS/nfs1se.desktop" <<ENTRADA
[Desktop Entry]
Type=Application
Version=1.0
Name=Need For Speed SE
GenericName=Juego de carreras
Comment=The Need For Speed: Special Edition (1996) sobre DOSBox-X
Exec="$DESTINO/jugar.sh"
Path=$DESTINO
Icon=nfs1se
Terminal=false
Categories=Game;ArcadeGame;
Keywords=need;for;speed;nfs;carreras;racing;dos;
StartupNotify=false
Actions=estirado;ventana;

[Desktop Action estirado]
Name=Abrir estirado a 16:9
Exec="$DESTINO/jugar.sh" --ancho

[Desktop Action ventana]
Name=Abrir en ventana
Exec="$DESTINO/jugar.sh" --ventana
ENTRADA

command -v update-desktop-database >/dev/null && update-desktop-database "$APPS" 2>/dev/null
command -v gtk-update-icon-cache  >/dev/null && gtk-update-icon-cache -f -t "$ICONOS" 2>/dev/null

verde "    creado: $APPS/nfs1se.desktop"
