# Registro de cambios

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/); versionado [SemVer](https://semver.org/lang/es/).

## [1.0.0] — 2026-08-12

Primera versión. Instalación verificada de principio a fin: arranca, reproduce
los vídeos y el motor 3D dibuja las pistas.

### Añadido
- `instalar.sh`: instalación completa en un comando, sin preguntas por el camino.
  Descarga reanudable, verificación por md5 y conversión del volcado MODE1/2352.
- Instalación **sin pasar por el instalador de DOS**: se generan `NFS.CFG` y
  `PATHS.DAT`, los dos ficheros que ese instalador crea y sin los cuales el juego
  arranca y se cierra sin mensaje. El resultado es idéntico fichero a fichero al
  del instalador original, comprobado comparando ambas instalaciones.
- Parche de los vídeos corruptos: 1 byte en `NFS.EXE` (`0x607E6`, `00` → `08`).
  El ejecutable original queda al lado como `NFS.EXE.original`.
- `scripts/jugar.sh`: lanzador con modo 4:3 (por defecto), `--ancho` para
  estirar a 16:9, `--ventana` y `--ayuda`. Comprueba antes de arrancar que
  existan `NFS.CFG` y `PATHS.DAT`.
- Entrada en el menú de aplicaciones con el icono del propio CD y las dos
  variantes como acciones.
- README con enlaces de descarga verificados y explicación de cada defecto.

### Corregido
- `quit warning = false` en la configuración: sin esto DOSBox-X abre un diálogo
  al recibir una señal de cierre y se queda esperando, dejando procesos vivos y
  ventanas sueltas por el escritorio.
- `vmemsize` estaba en la sección `[dosbox]`, donde DOSBox-X la ignora sin
  avisar; va en `[video]`.
- Ruta de capturas absoluta: siendo relativa, se creaban en el directorio desde
  el que se lanzara el guion.

### Verificado
- **No existe versión en español**: el selector de idioma del instalador es un
  conmutador de dos posiciones (English ↔ Deutsch) y las únicas cadenas de idioma
  de los ejecutables son `ENGLISH` y `GERMAN`.
- **No hay 16:9 posible** con un parche razonable: forzar 856x480 cierra el
  juego, y forzar 800x600 —un modo VESA que existe seguro, usado como control—
  también.
- La versión Windows del CD no es alternativa: con Wine 11 revienta al arrancar
  con un fallo de página en la dirección 0.

### Descartado tras medirlo
- `cycles = max` sin límite: gasta un núcleo entero y no aporta ni un fotograma
  frente a `max limit 100000`.
