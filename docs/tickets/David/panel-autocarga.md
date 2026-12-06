# El panel de balanceo abre solo su propio proyecto

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium

## Por qué
Ahora hay que pulsar «Abrir proyecto» y elegir la carpeta cada vez, y en los worktrees hay que pegar la ruta del suyo. El panel vive dentro del proyecto: debería cargar solo la carpeta donde está, así cada worktree abre siempre el de su rama.

## Qué hay que hacer
- Un lanzador en `tools/balance/` (por ejemplo `abrir-panel.cmd` y un `.ps1`) que arranque un servidor local mínimo, sin instalar nada (PowerShell, `HttpListener`), sobre la carpeta del proyecto en la que está, elija un puerto libre y abra el panel en el navegador.
- El panel detecta que va servido por el lanzador y carga ese proyecto solo, sin «Abrir proyecto». Leer y escribir archivos pasa por el servidor (en `project.js`: `getFileHandle`, `readText`, `readBlob`, `writeText`, `exists`, listar carpetas y borrar las oleadas quitadas), y solo dentro de la carpeta del proyecto.
- Todo lo demás igual: Guardar, Descartar, Recargar, ▶ Jugar (en la carpeta servida). Si se abre `index.html` a mano, sigue funcionando «Abrir proyecto» como ahora.
- El servidor se cierra al cerrar su ventana (o tras un rato sin peticiones) y no se queda escuchando fuera de `localhost`.
- Que los chats de tickets abran el panel con el lanzador de su worktree en vez de pedir al usuario que elija la carpeta (revisar las skills que lo mencionan).
- Actualizar `docs/CLAUDE-CODE.md` › "Panel de balanceo" (cómo se abre).

## Qué leer
- docs/CLAUDE-CODE.md › "Panel de balanceo"
- tools/balance/project.js › `openWithHandle()`, `getFileHandle()`, `readText()`, `writeText()`, `exists()`, `loadDir()`
- tools/balance/app.js (botón «Abrir proyecto»)
- tools/balance/launcher/lanzar.ps1 (cómo lanza ▶ Jugar)

## Archivos que toca
- tools/balance/project.js, tools/balance/app.js, tools/balance/index.html
- tools/balance/abrir-panel.cmd y su `.ps1` (nuevos)
- docs/CLAUDE-CODE.md
- .claude/skills/ que digan cómo abrir el panel (si alguna lo dice)

## Cómo se prueba a mano
1. En la carpeta del ticket, doble clic en `tools/balance/abrir-panel.cmd`.
2. El panel debería abrirse con ese proyecto ya cargado, sin elegir carpeta.
3. Cambiar un valor y Guardar: `git diff` debería enseñar el cambio en esa carpeta. Descartar y ▶ Jugar funcionan.
4. Abrir el de la carpeta principal a la vez: cada uno carga su carpeta.
