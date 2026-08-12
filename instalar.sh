#!/usr/bin/env bash
#
# The Need For Speed: Special Edition (1996) en Linux, en un solo comando.
#
#   ./instalar.sh [directorio-destino]
#
# Por defecto instala en /opt/games/Need For Speed I SE.
# No pide nada por el camino: descarga el CD, lo convierte, instala el juego,
# aplica el parche de los videos y deja el lanzador en el menu de escritorio.

set -uo pipefail
AQUI="$(dirname "$(readlink -f "$0")")"
DESTINO="${1:-/opt/games/Need For Speed I SE}"
DESCARGAS="${TMPDIR:-/var/tmp}/nfs1se-descarga"

# shellcheck source=scripts/comun.sh
. "$AQUI/scripts/comun.sh"

echo
azul "The Need For Speed: Special Edition -- instalacion"
echo "  destino:   $DESTINO"
echo "  descargas: $DESCARGAS"
echo

"$AQUI/scripts/dependencias.sh"        || morir "faltan dependencias"
"$AQUI/scripts/descargar-cd.sh" "$DESCARGAS" || morir "no se pudo obtener la imagen del CD"
"$AQUI/scripts/instalar-juego.sh" "$DESCARGAS/nfs1se.iso" "$DESTINO" "$AQUI" || morir "fallo la instalacion"
"$AQUI/scripts/crear-lanzador.sh" "$DESTINO" "$AQUI"     || aviso "no se pudo crear el lanzador de escritorio"

echo
verde "Listo."
echo
echo "  Jugar:            \"$DESTINO/jugar.sh\""
echo "  Estirado a 16:9:  \"$DESTINO/jugar.sh\" --ancho"
echo "  Ayuda:            \"$DESTINO/jugar.sh\" --ayuda"
echo
echo "  Tambien esta en el menu de aplicaciones como \"Need For Speed SE\"."
echo
aviso "  Los menus del juego son de RATON, no de teclado."
aviso "  Se puede borrar $DESCARGAS para recuperar ~1,1 GB."
