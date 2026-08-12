#!/usr/bin/env bash
# Comprueba lo necesario y ofrece instalarlo.

set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/comun.sh"

# orden: mandato -> paquete de Debian/Ubuntu
declare -A NECESARIO=(
  [dosbox-x]=dosbox-x
  [bchunk]=bchunk
  [curl]=curl
  [unzip]=unzip
  [python3]=python3
)
# uno de estos dos hace falta para abrir la ISO
EXTRACTORES=(7z bsdtar)
PAQ_EXTRACTOR=p7zip-full

azul "1/4  Dependencias"

faltan=()
for cmd in "${!NECESARIO[@]}"; do
  command -v "$cmd" >/dev/null || faltan+=("${NECESARIO[$cmd]}")
done

hay_extractor=no
for e in "${EXTRACTORES[@]}"; do
  command -v "$e" >/dev/null && { hay_extractor=si; break; }
done
[ "$hay_extractor" = no ] && faltan+=("$PAQ_EXTRACTOR")

if [ ${#faltan[@]} -eq 0 ]; then
  verde "    todo presente"
  exit 0
fi

aviso "    faltan: ${faltan[*]}"

if ! command -v apt-get >/dev/null; then
  rojo "    Esta distribucion no usa apt. Instala a mano: ${faltan[*]}"
  exit 1
fi

echo "    Se van a instalar con apt (hara falta la contrasena de sudo)."
sudo apt-get update -qq && sudo apt-get install -y "${faltan[@]}" || {
  rojo "    no se pudieron instalar"; exit 1; }

verde "    instaladas"
