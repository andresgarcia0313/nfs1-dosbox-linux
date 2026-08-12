#!/usr/bin/env python3
"""Genera los dos ficheros que normalmente crea el instalador de DOS.

    generar-config.py <directorio-de-instalacion>

Sin ellos, NFS.EXE arranca DOS4GW y se cierra sin decir nada, que es el fallo
mas desconcertante del juego. Se generan aqui para que la instalacion sea
automatica y nadie tenga que navegar los menus del instalador de 1996.

PATHS.DAT son 19 registros de 80 bytes: una ruta terminada en nulo y relleno.
Las rutas que empiezan por D: se leen del CD; las relativas, del disco duro.
"""
import sys
from pathlib import Path

# El orden importa: el juego indexa por posicion, no busca por nombre.
RUTAS = [
    "gamedata/config/",
    "gamedata/savegame/",
    "D:\\frontend\\speech\\",
    "simdata\\soundbnk\\",
    "D:\\frontend\\music\\",
    "frontend\\art\\",
    "gamedata/modem/",
    "D:\\frontend\\movie\\",
    "gamedata/replay/",
    "D:\\simdata\\misc\\",
    "D:\\simdata\\etrackfm\\",
    "D:\\simdata\\ntrackfm\\",
    "D:\\simdata\\slides\\",
    "simdata\\carFams\\",
    "simdata\\soundbnk\\",
    "D:\\simdata\\carspecs\\",
    "D:\\simdata\\dash\\",
    "D:\\simdata\\misc\\",
    "D:\\frontend\\show\\",
]
TAM_REGISTRO = 80

# Tarjeta de sonido, videos activados, idioma y sin conexion remota.
# Los otros valores que acepta el ejecutable: NOSOUND, NOVIDEO, LOWVIDEO, GERMAN.
# 28 bytes exactos, sin salto de linea final (asi lo escribe el instalador).
NFS_CFG = b"SB16 VIDEO ENGLISH NOREMOTE "


def main() -> int:
    destino = Path(sys.argv[1])
    cfg = destino / "GAMEDATA" / "CONFIG"
    cfg.mkdir(parents=True, exist_ok=True)

    datos = bytearray()
    for ruta in RUTAS:
        crudo = ruta.encode("ascii") + b"\0"
        if len(crudo) > TAM_REGISTRO:
            raise ValueError(f"ruta demasiado larga: {ruta}")
        datos += crudo.ljust(TAM_REGISTRO, b"\0")

    (cfg / "PATHS.DAT").write_bytes(bytes(datos))
    (destino / "NFS.CFG").write_bytes(NFS_CFG)
    print(f"    PATHS.DAT ({len(datos)} bytes, {len(RUTAS)} rutas) y NFS.CFG")
    return 0


if __name__ == "__main__":
    sys.exit(main())
