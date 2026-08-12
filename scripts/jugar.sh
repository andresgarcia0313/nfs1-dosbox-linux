#!/usr/bin/env bash
# The Need For Speed: Special Edition (1996) -- version MS-DOS sobre DOSBox-X
#
#   ./jugar.sh            pantalla completa, geometria correcta (4:3 con bandas)
#   ./jugar.sh --ancho    estirado a 16:9: llena la pantalla pero deforma
#   ./jugar.sh --ventana  en ventana, para depurar
#   ./jugar.sh --ayuda    esta ayuda
#
# Se pueden combinar (--ancho --ventana). Cualquier otro argumento se pasa
# tal cual a dosbox-x.
#
# POR QUE DOSBox-X Y NO WINE
# El CD trae NFS_DOS.EXE (DOS) y NFS_WIN.EXE (Windows 95). El de Windows depende
# del DirectDraw 2 de Win95: dejo de arrancar en XP y hoy solo funciona a medias
# enganchandolo con DxWnd, que no existe para Linux. Probado aqui con Wine 11:
# revienta al arrancar con un fallo de pagina en la direccion 0. PCGamingWiki y
# los instaladores de Lutris recomiendan la version DOS emulada.
#
# LA RELACION DE ASPECTO
# El juego dibuja a 640x480 y no existe ningun parche widescreen para NFS1.
# Reescribir las llamadas de cambio de modo del ejecutable a 856x480 (16:9) o a
# 800x600 hace que se cierre al instante, asi que por aqui no hay salida
# practica. Por defecto va en 4:3 centrado, que es lo unico que no deforma.
#
# EL PARCHE DE LOS VIDEOS
# NFS.EXE lleva 1 byte cambiado en 0x607E6 (00 -> 08). Sin el, los videos salen
# como ruido de colores. El original intacto esta al lado como NFS.EXE.original.

set -uo pipefail
DIR="$(dirname "$(readlink -f "$0")")"

HD="$DIR/hd"
ISO="$DIR/cd.iso"
CONF="$DIR/dosbox-x.conf"

uso() {
  sed -n '2,10p' "$(readlink -f "$0")" | sed 's/^# \{0,1\}//'
}

EXTRA=()
RESTO=()
while [ $# -gt 0 ]; do
  case "$1" in
    --ancho)          EXTRA+=(-set "render aspect=false") ;;
    --ventana)        EXTRA+=(-set "sdl fullscreen=false") ;;
    -h|--ayuda|--help) uso; exit 0 ;;
    *)                RESTO+=("$1") ;;
  esac
  shift
done

command -v dosbox-x >/dev/null || { echo "ERROR: falta dosbox-x (sudo apt install dosbox-x)" >&2; exit 1; }

# NFS.CFG y PATHS.DAT los crea el instalador de DOS. Sin ellos el juego arranca
# DOS4GW y se cierra sin decir nada, que es el fallo mas desconcertante de todos.
for f in "$HD/NFSSE/NFS.EXE" \
         "$HD/NFSSE/NFS.CFG" \
         "$HD/NFSSE/GAMEDATA/CONFIG/PATHS.DAT" \
         "$ISO" "$CONF"; do
  [ -e "$f" ] || { echo "ERROR: falta $f" >&2; exit 1; }
done

exec dosbox-x -conf "$CONF" \
  -c "mount c \"$HD\"" \
  -c "imgmount d \"$ISO\" -t iso" \
  -c "c:" \
  -c "cd \\NFSSE" \
  -c "NFS.EXE" \
  -c "exit" \
  "${EXTRA[@]}" "${RESTO[@]}"
