#!/usr/bin/env bash
# Descarga la imagen del CD desde Internet Archive y la convierte a ISO.
#
#   ./descargar-cd.sh <directorio-de-descargas>
#
# Si ya tienes el CD original, salta este paso: pon tu propia imagen en
# <directorio>/nfs1se.iso y el instalador la usara tal cual.

set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/comun.sh"

DIR="${1:?falta el directorio de descargas}"
URL="https://archive.org/download/TheNeedForSpeedSEUSARerelease/Road%20%26%20Track%20Presents%20-%20The%20Need%20for%20Speed%20SE%20%28USA%29%20%28Rerelease%29.zip"
ZIP_BYTES=481135602
BIN_MD5=8999442e0357417dbf6550e23e644f8c

azul "2/4  Imagen del CD"
mkdir -p "$DIR" || morir "no puedo crear $DIR"

if [ -f "$DIR/nfs1se.iso" ]; then
  verde "    ya existe nfs1se.iso, se reutiliza"
  exit 0
fi

if [ ! -f "$DIR/nfs1se.zip" ] || [ "$(stat -c%s "$DIR/nfs1se.zip")" -ne "$ZIP_BYTES" ]; then
  echo "    descargando 481 MB (se puede reanudar si se corta)..."
  for intento in 1 2 3 4 5; do
    curl -# -L --retry 5 --retry-delay 3 -C - -o "$DIR/nfs1se.zip" "$URL"
    [ "$(stat -c%s "$DIR/nfs1se.zip" 2>/dev/null || echo 0)" -eq "$ZIP_BYTES" ] && break
    aviso "    reanudando (intento $intento)"
  done
fi
[ "$(stat -c%s "$DIR/nfs1se.zip" 2>/dev/null || echo 0)" -eq "$ZIP_BYTES" ] \
  || morir "la descarga no tiene el tamano esperado ($ZIP_BYTES bytes)"
verde "    descargada"

echo "    extrayendo..."
unzip -o -q "$DIR/nfs1se.zip" -d "$DIR" || morir "no se pudo descomprimir"
BIN=$(find "$DIR" -maxdepth 1 -xdev -name '*.bin' | head -1)
CUE=$(find "$DIR" -maxdepth 1 -xdev -name '*.cue' | head -1)
[ -n "$BIN" ] && [ -n "$CUE" ] || morir "el zip no traia el par BIN/CUE esperado"

echo "    verificando la imagen..."
echo "$BIN_MD5  $BIN" | md5sum -c - >/dev/null 2>&1 \
  || morir "el volcado no coincide con el esperado (md5 $BIN_MD5)"
verde "    integridad correcta"

# El volcado es MODE1/2352: ni 7z ni mount lo abren. bchunk lo pasa a ISO.
echo "    convirtiendo a ISO..."
bchunk "$BIN" "$CUE" "$DIR/nfs1se" >/dev/null 2>&1 || morir "bchunk fallo"
mv -f "$DIR/nfs1se01.iso" "$DIR/nfs1se.iso" || morir "bchunk no genero la ISO"
rm -f "$BIN"      # ya no hace falta: libera 655 MB
verde "    listo: $DIR/nfs1se.iso"
