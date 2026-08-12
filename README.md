# The Need For Speed: Special Edition (1996) en Linux

Instalación de un solo comando, con los vídeos arreglados y el juego listo en el
menú de aplicaciones. Probado en Kubuntu 26.04 con Plasma 6 sobre Wayland.

![En carrera](imagenes/02-en-carrera.jpg)

---

## Índice

- [Instalación](#instalación)
- [Cómo se juega](#cómo-se-juega)
- [Descargas](#descargas)
- [Por qué DOSBox-X y no Wine](#por-qué-dosbox-x-y-no-wine)
- [Los vídeos corruptos, y el byte que los arregla](#los-vídeos-corruptos-y-el-byte-que-los-arregla)
- [Sobre el 16:9](#sobre-el-169)
- [Idioma: no hay español](#idioma-no-hay-español)
- [Rendimiento](#rendimiento)
- [Problemas frecuentes](#problemas-frecuentes)
- [Qué hace el instalador, paso a paso](#qué-hace-el-instalador-paso-a-paso)
- [Créditos](#créditos)

---

## Instalación

```bash
git clone https://github.com/andresgarcia0313/nfs1-dosbox-linux.git
cd nfs1-dosbox-linux
./instalar.sh
```

Eso es todo. Descarga la imagen del CD, la verifica, la convierte, instala el
juego, aplica el parche de los vídeos y crea el lanzador. Tarda lo que tarde la
descarga de 481 MB; el resto es menos de un minuto.

Para instalar en otro sitio: `./instalar.sh ~/juegos/nfs1`

**Si ya tienes tu propio CD**, salta la descarga: pon tu imagen en
`/var/tmp/nfs1se-descarga/nfs1se.iso` antes de lanzar el instalador y la usará.

Dependencias (las instala solo si faltan, con apt): `dosbox-x`, `bchunk`,
`curl`, `unzip`, `p7zip-full`, `python3`.

## Cómo se juega

| Comando | Qué hace |
|---|---|
| `./jugar.sh` | Pantalla completa, geometría correcta (4:3 centrado) |
| `./jugar.sh --ancho` | Estirado a 16:9: llena la pantalla, pero deforma |
| `./jugar.sh --ventana` | En ventana |
| `./jugar.sh --ayuda` | Ayuda |

También aparece en el menú de aplicaciones como **Need For Speed SE**; las dos
variantes están como acciones del icono (clic derecho).

Dentro del juego **los menús son de ratón**, no de teclado. `F12 + F` alterna
pantalla completa y `F12 + C` abre la configuración de DOSBox-X.

![Menú principal](imagenes/01-menu-principal.jpg)

## Descargas

El juego es abandonware: EA no lo vende en ninguna tienda, no está en GOG ni en
Steam. El instalador descarga esto:

| Qué | Dónde | Tamaño | Verificación |
|---|---|---|---|
| Volcado del CD (USA, re-edición) | [archive.org/details/TheNeedForSpeedSEUSARerelease](https://archive.org/details/TheNeedForSpeedSEUSARerelease) | 481 135 602 B (zip) | md5 del BIN: `8999442e0357417dbf6550e23e644f8c` |

El zip contiene un volcado *redump* en BIN/CUE **MODE1/2352**, que ni `7z` ni
`mount -o loop` saben abrir; hay que convertirlo con `bchunk`. El instalador lo
hace y comprueba el md5 antes de seguir.

Espejos alternativos, por si archive.org cambia el objeto:

- [Need for Speed, The - Special Edition (1996)(Electronic Arts)](https://archive.org/details/Need_for_Speed_The_-_Special_Edition_1996_Electronic_Arts) — ISO directa, 541 816 832 B
- [Road & Track Presents: The Need for Speed SE](https://archive.org/details/NFSSEBBC) — imagen MODE1/2352, 655 328 352 B

Este repositorio **no contiene ningún archivo del juego**: solo guiones,
configuración y capturas de pantalla.

## Por qué DOSBox-X y no Wine

El CD trae dos ejecutables: `NFS_DOS.EXE` (MS-DOS) y `NFS_WIN.EXE` (Windows 95).

El de Windows depende de DirectDraw 2. Dejó de arrancar a partir de Windows XP y
hoy, en Windows, solo funciona a medias: hay que engancharlo con DxWnd, prestarle
una `dplay.dll`, y editar `PATHS.DAT` con un editor hexadecimal para cambiarle la
letra de unidad. DxWnd no existe para Linux. Probado con Wine 11 en un prefijo
limpio: revienta al arrancar con un fallo de página en la dirección 0.

Tanto [PCGamingWiki](https://www.pcgamingwiki.com/wiki/The_Need_for_Speed) como
los instaladores de [Lutris](https://lutris.net/games/the-need-for-speed) apuntan
a lo mismo: usar la versión DOS emulada. El problema no está en la capa de
Windows, sino en un motor gráfico de 1996.

## Los vídeos corruptos, y el byte que los arregla

Es el fallo más citado del juego: los vídeos salen como ruido de colores.

![Vídeo corrupto](imagenes/04-video-corrupto.jpg)

La causa la documentó [os2museum](https://www.os2museum.com/wp/need-for-speed-se-video-glitch/):
la rutina que cambia de modo gráfico acepta una profundidad de color opcional y,
si se le pasa cero, elige 16 bits cuando ese modo existe. La reproducción de
vídeo pide 320x200 con cero, **pero su descompresor asume 8 bits**. Las tarjetas
de 1996 no ofrecían 320x200 a 16 bits, así que caían a 8 por accidente y el fallo
nunca se veía. Un emulador moderno sí ofrece ese modo, y el vídeo se rompe.

El arreglo es un byte en `NFS.EXE`, posición `0x607E6`, de `00` a `08`. En el
ejecutable el contexto es:

```
6a 00              push 0        <- profundidad de color: automática
68 c8 00 00 00     push 200
68 40 01 00 00     push 320
e8 ...             call
```

Es literalmente `initgraphics(320, 200, 0)`. Poniendo `push 8` se pide 8 bits de
forma explícita. Las otras trece llamadas a esa misma función ya pasaban `8`;
esta era la única que pasaba `0`.

![Vídeo correcto](imagenes/03-video-correcto.jpg)

PCGamingWiki propone en su lugar poner `allow low resolution vesa modes = false`
en DOSBox-X, que borra el modo problemático del emulador. Funciona, pero es más
basto: elimina modos legítimos en vez de arreglar la causa. Aquí se usa el parche,
y el ejecutable original queda intacto al lado como `NFS.EXE.original`.

## Sobre el 16:9

**No existe** ningún parche widescreen para NFS 1, a diferencia de NFS IV.

Se intentó a mano, reescribiendo en el ejecutable las llamadas de cambio de modo,
que llevan el ancho y el alto como valores inmediatos:

| Resolución forzada | Resultado |
|---|---|
| 856x480 (16:9 exacto) | El juego se cierra al instante |
| 800x600 (modo VESA estándar, puesto como control) | El juego se cierra al instante |

Que falle también con un modo que existe con seguridad descarta que el problema
sea la disponibilidad. Lo que **no** demuestra es que el motor sea incapaz: el
binario contiene 189 apariciones más del valor 640 y 135 del 480 en pasos de
línea, recortes y tablas, así que parchear una veintena de llamadas deja unas 170
constantes intactas. Conseguir 16:9 real pediría ingeniería inversa sería del
motor, no un parche de unos bytes. Nadie lo ha hecho en treinta años.

Quedan dos opciones, ambas disponibles: **4:3 centrado** (por defecto, geometría
correcta) o **estirado** con `--ancho` (llena la pantalla, todo un 33% más ancho).

## Idioma: no hay español

Comprobado en el propio juego, no por lo que diga una web:

- El selector de idioma del instalador es un **conmutador de dos posiciones**:
  English ↔ Deutsch.
- `NFS.CFG` guarda literalmente `SB16 VIDEO ENGLISH NOREMOTE`.
- Las únicas cadenas de idioma en los ejecutables son `ENGLISH` y `GERMAN`.

La voz del comentarista es inglesa y los menús son imágenes, no texto. Tampoco
existe traducción de aficionados.

## Rendimiento

Medido con `ffmpeg -vf mpdecimate` contando fotogramas únicos durante la demo de
atracción, con una sola instancia del emulador:

| Velocidad de emulación | Fotogramas | CPU |
|---|---|---|
| `fixed 20000` (clase 486) | 15,0 | 58% |
| `max limit 100000` (Pentium ~100) | 15,2 | 63% |
| `max` (sin límite) | 15,2 | 105% |

Dar más potencia no sube los fotogramas, y `max` sin límite gasta un núcleo
entero a cambio de nada. Por eso la configuración se queda en `max limit 100000`.

**Cómo leer esta tabla:** que un 486 emulado dé lo mismo que un Pentium sin
límite indica que la demo va a ritmo fijo por temporizador. Sirve para elegir la
velocidad de emulación sin desperdiciar CPU, **no** para medir la fluidez
conduciendo. Si el juego se siente lento, sube `cycles` en `dosbox-x.conf`.

## Problemas frecuentes

**El juego arranca y se cierra sin decir nada.** Faltan `NFS.CFG` o
`GAMEDATA/CONFIG/PATHS.DAT`. Copiar el CD a mano no basta: hay que generarlos
(el instalador lo hace). El lanzador comprueba que existan antes de arrancar.

**Salen diálogos "Are you sure you want to quit?".** DOSBox-X los abre al recibir
una señal de cierre y se queda esperando respuesta, dejando procesos vivos. La
configuración incluida trae `quit warning = false` para evitarlo.

**Faltan vídeos, música o pistas.** La ISO no está montada. El juego lee los datos
pesados de la unidad `D:`, así que el lanzador la monta siempre; no muevas
`cd.iso` del directorio del juego.

**El ratón no responde en los menús.** Los menús son de ratón; asegúrate de que
la ventana tiene el foco. Con `autolock` activado, el primer clic captura el
puntero.

**Automatizando en un servidor X virtual:** poner `DISPLAY` no basta si la sesión
es Wayland, porque SDL prefiere Wayland e ignora `DISPLAY`. Hace falta
`unset WAYLAND_DISPLAY` y `SDL_VIDEODRIVER=x11`. Y sin un gestor de ventanas, el
ratón no llega al juego aunque el teclado sí.

## Qué hace el instalador, paso a paso

1. **Dependencias.** Comprueba y ofrece instalar lo que falte.
2. **Imagen del CD.** Descarga (reanudable), verifica el md5 y convierte el
   volcado MODE1/2352 a ISO con `bchunk`.
3. **Instalación.** Extrae de la ISO exactamente los mismos archivos que copia la
   *Recommended install* del CD (31 MB), genera `NFS.CFG` y `PATHS.DAT` —los dos
   ficheros que normalmente crea el instalador de DOS, y que aquí se generan para
   no tener que navegar menús de 1996— y aplica el parche de los vídeos.
4. **Lanzador.** Crea la entrada del menú de aplicaciones con el icono del CD.

El resultado es idéntico, fichero a fichero, al que produce el instalador
original: verificado comparando ambas instalaciones.

## Créditos

- **Michal Necasek** ([os2museum](https://www.os2museum.com/wp/need-for-speed-se-video-glitch/)),
  por diagnosticar el fallo de los vídeos hasta el byte exacto, en 2011.
- **PCGamingWiki** y **Lutris**, por documentar que el camino es la versión DOS.
- **DOSBox-X**, por un emulador que hace todo esto posible.
- **Internet Archive**, por conservar el volcado del CD.

*The Need For Speed* y *Road & Track* son marcas de sus respectivos dueños. Este
repositorio no distribuye nada del juego.
