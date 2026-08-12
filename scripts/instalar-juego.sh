#!/usr/bin/env bash
# Instala el juego desde la ISO, sin pasar por el instalador de DOS.
#
#   ./instalar-juego.sh <iso> <destino> <raiz-del-repositorio>
#
# Replica lo que hace la "Recommended install" del CD (unos 31 MB en el disco
# duro emulado; el resto se lee del CD, que por eso queda montado siempre).

set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/comun.sh"

ISO="${1:?falta la ISO}"; DESTINO="${2:?falta el destino}"; REPO="${3:?falta la raiz}"
CD="${TMPDIR:-/var/tmp}/nfs1se-cd"
HD="$DESTINO/hd/NFSSE"
OFFSET_VIDEO=$((0x607E6))

# Locuciones del comentarista que el instalador copia a la raiz del juego.
VOCES=(BESTLAST BESTTIME EIGHTH FIFTH FINALLAP FIRST FOURTH SECOND SEVENTH SIXTH THIRD)

azul "3/4  Instalando el juego"

rm -rf "$CD"; mkdir -p "$CD"
extraer_iso "$ISO" "$CD" || morir "no se pudo abrir la ISO (hace falta 7z o bsdtar)"
[ -f "$CD/NFS_DOS.EXE" ] || morir "la ISO no parece la del CD de NFS SE"

# FRONTEND y SIMDATA tienen que existir ANTES del cp -r: si no, cp copia el
# contenido del origen en vez del directorio, y el juego no encuentra nada.
mkdir -p "$HD"/{FRONTEND,SIMDATA,GAMEDATA/{CONFIG,MODEM,REPLAY,SAVEGAME}} \
  || morir "no puedo escribir en $DESTINO"

echo "    copiando datos..."
cp -r "$CD/FRONTEND/ART"       "$HD/FRONTEND/"
rm -rf "$HD/FRONTEND/ART/IART"   # arte del instalador, que el juego no usa
cp -r "$CD/SIMDATA/CARFAMS"    "$HD/SIMDATA/"
cp -r "$CD/SIMDATA/SOUNDBNK"   "$HD/SIMDATA/"
cp    "$CD/GAMEDATA/CONFIG/CONFIG.DAT" "$HD/GAMEDATA/CONFIG/"
cp    "$CD/GAMEDATA/MODEM/MODEMS.CFG"  "$HD/GAMEDATA/MODEM/"
cp    "$CD/GAMEDATA/REPLAY/"*.RPL      "$HD/GAMEDATA/REPLAY/" 2>/dev/null
cp    "$CD/DOS4GW.EXE" "$CD/JCU.EXE" "$CD/JCU.PIF" "$HD/"
cp    "$CD/NFSICONN.ICO" "$HD/" 2>/dev/null   # icono original, para el lanzador
for v in "${VOCES[@]}"; do
  cp "$CD/FRONTEND/SPEECH/$v.EAS" "$HD/" 2>/dev/null
done
cp "$CD/NFS_DOS.EXE" "$HD/NFS.EXE"
cp "$CD/NFS_DOS.EXE" "$HD/NFS.EXE.original"
chmod -R u+w "$HD"

echo "    generando la configuracion..."
python3 "$REPO/scripts/generar-config.py" "$HD" || morir "no se pudo generar la configuracion"

# Parche de los videos: initgraphics(320,200,0) elige 16bpp pero el codec
# asume 8bpp. Cambiar el "push 0" por "push 8" lo arregla. Detalle en el README.
echo "    parcheando los videos..."
python3 - "$HD/NFS.EXE" "$OFFSET_VIDEO" <<'PY' || morir "no se pudo aplicar el parche"
import sys
ruta, off = sys.argv[1], int(sys.argv[2])
d = bytearray(open(ruta, 'rb').read())
if len(d) != 1254591:
    sys.exit(f"    tamano inesperado de NFS.EXE: {len(d)}")
if d[off] == 0x08:
    print("    ya estaba parcheado")
elif d[off] == 0x00:
    d[off] = 0x08
    open(ruta, 'wb').write(d)
    print("    hecho (1 byte)")
else:
    sys.exit(f"    byte inesperado en {off:#x}: {d[off]:#04x}")
PY

echo "    copiando el CD y los guiones..."
cp -f "$ISO" "$DESTINO/cd.iso"
cp -f "$REPO/config/dosbox-x.conf" "$DESTINO/"
cp -f "$REPO/scripts/jugar.sh"     "$DESTINO/"
chmod +x "$DESTINO/jugar.sh"
# La ruta de capturas vive en el .conf y debe apuntar al directorio elegido.
sed -i "s|^captures .*|captures          = $DESTINO/capturas|" "$DESTINO/dosbox-x.conf"
rm -rf "$CD"

verde "    instalado en $DESTINO ($(du -shx "$DESTINO" | cut -f1))"
