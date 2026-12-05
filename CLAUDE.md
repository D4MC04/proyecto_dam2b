# Astro Artillery (Godot 4, 2D)

## Estructura
- scripts/: lógica GDScript. scenes/: escenas. resources/: Resource (datos). assets/: sprites y audio.
- docs/: documentación del proyecto (ver abajo).

## Convenciones de código
- Guía oficial de estilo de GDScript: indentación con tabs, snake_case en variables y funciones, PascalCase en clases, UPPER_SNAKE_CASE en constantes.
- Identificadores (variables, funciones, clases, señales, nodos) en inglés. Comentarios en español.
- GDScript tipado siempre.
- Si el código existente no sigue estas reglas, seguir estas reglas, no el código existente.

## Escenas y mapas
- Se pueden crear y editar .tscn y .tres (UI, escenas de juego, TileSet).
- No cambiar los uid= ni los id de ext_resource existentes.
- Los mapas con TileMapLayer se generan con un script a partir de datos (cuadrícula de texto o Resource). No escribir tile_map_data a mano.
- Al renombrar variables, funciones, señales o nodos, actualizar también sus referencias en .tscn y .tres.
- Dar nombres claros a los nodos nuevos.

## Documentación
- Diseño actual: @docs/DESIGN.md. El detalle por sistema está en docs/design/: leer solo el que toque.
- Tickets en `docs/tickets/<creador>/nombre.md`: una carpeta por creador, cuyo nombre sale de la variable de entorno `AUTHOR`. Se buscan por nombre con `docs/tickets/*/nombre.md`. Hacer solo el ticket indicado.
- Antes de implementar, comprobar que no contradice la sección "Decidido" de DESIGN.md. Si contradice, parar y avisar.
- Al terminar una tarea, primero revisar que el panel de balanceo sigue al día y funcionando, y actualizarlo si no (`.claude/skills/commit/SKILL.md` › "Panel de balanceo"). Solo después: actualizar el docs/design/ afectado (y DESIGN.md si cambia algo general) y borrar el archivo de la tarea.
- No crear otros .md sin que se pida.

## Flujo de tickets
- Guía para el usuario: docs/CLAUDE-CODE.md. Formato de ticket: docs/tickets/_plantilla.md.
- Comandos: `/ideas` (Claude propone tickets), `/add` (tickets con las ideas del usuario), `/board` (estado, choques y tandas), `/accept` (acepta y arranca tickets), `/work nombre` (implementa), `/fix` (arregla lo que falla al probar), `/test` (abre Godot en el punto de prueba), `/check` (revisa sin tocar nada), `/commit` (revisa lo pendiente, prueba y commitea en la rama), `/merge` (commitea lo pendiente, abre el PR y lo fusiona en main con squash), `/hub` (abre el chat central o le hace el relevo).
- Solo se implementan tickets con `Estado: aceptada`, cada uno en su rama `ticket/nombre` desde main. Nunca trabajar en main, salvo el commit del `Estado:` al aceptar.
- Solo se commitea con `/commit` y solo se sube con `/merge` (o dentro de `/work` y `/merge`, que los usan). Frases como "commitea", "sube", "va bien" o "listo" no commitean ni suben nada: recordar al usuario el comando.
- **Aceptar** (casillas o "acepto X") es la orden de empezar: seguir `.claude/skills/accept/SKILL.md`. Cada ticket va en su propio chat con worktree, no como subagente. Los que chocan con otro llevan `Espera a: otro` y los lanza el chat de ese otro al acabar su `/merge`.
- **Chat central** (`/hub`): carpeta principal, rama `main`, en Opus con esfuerzo high (necesita al menos el modelo y el esfuerzo de los tickets que lanza). Reparte tickets, recibe los avisos de subida y deja `main` local al día para que el usuario nunca haga `git pull` a mano. No implementa tickets. Las órdenes de tickets (`/add`, `/accept`, "acepto X", "lanza X") son siempre continuación del chat central: los lanza con `start_session` `initiation` "user_asked", nunca con tarjetas ("offer" u "own_initiative"). Si la app no le deja, lo dice en una línea ("X ya se puede lanzar: escribe 'lanza X'").
- Para probar, usar el agente `probador`.
- Comandos `gh`: si existe la variable `GH_USER`, lanzarlos con la cuenta de este proyecto sin guardar el token: `GH_TOKEN="$(gh auth token --user "$GH_USER")" gh ...`.
- Avisar al usuario de qué comando toca, al final de la respuesta, en una línea:
  - Pregunta qué tickets quedan o cuáles se pueden hacer a la vez → `/board`.
  - Quiere arreglar o añadir algo concreto → `/add`. Pide ideas → `/ideas`.
  - Ticket aceptado → `/work nombre`, con el modelo y el esfuerzo que pone el ticket.
  - Tras `/work` → probar a mano en Godot (ya abierto por `/test`; si se cerró, `/test`); si falla, `/fix qué falla`; si va bien, `/merge`.
  - Ticket ya en main → decir que su chat, su worktree y su rama ya se borraron.
  - Otro ticket o tema distinto al del chat → chat nuevo. Chat central de más de ~60k → `/hub` (relevo).
  - Tarea mecánica en Opus → bajar a Sonnet o Haiku. Sonnet atascado dos veces → subir a Opus.

## Ahorro de tokens
- Cada llamada a una herramienta reenvía todo el contexto: hacer las menos posibles.
- Juntar en un solo comando de Bash (con `&&` o `;`) lo que no necesite ver el resultado anterior para decidir. Las llamadas independientes, en paralelo en el mismo mensaje.
- No releer archivos ya leídos ni comprobar lo que una herramienta ya confirmó.

## Sprites y visuales
- Pixel art 16x16. Seguir docs/design/art.md y el estilo de los sprites existentes en assets/.
- Cualquier cambio o asset visual (sprites, animaciones, efectos, UI, visuales hechos en código) sigue la skill `design` (`.claude/skills/design/SKILL.md` y sus reglas en `reglas.md`): decide si van bocetos o cambio directo y afina las reglas con cada corrección.

## Oleadas y niveles
- Diseñar, retocar o equilibrar oleadas (y decidir qué naves trae un nivel) sigue la skill `waves` (`.claude/skills/waves/SKILL.md` y sus reglas en `reglas.md`), que se afina con cada corrección.

## Antes de dar algo por terminado
- Comprobar con el agente `probador` que el proyecto carga sin errores en headless. Busca Godot en la variable de entorno `GODOT`, que cada uno pone en su `.claude/settings.local.json` (ver docs/CLAUDE-CODE.md).
- Commitear solo con `/commit` y subir solo con `/merge` (salvo el cambio de `Estado:` al aceptar).
- Al acabar una tarea (y tras cada cambio que haya que volver a probar), abrir yo Godot con `/test` (`.claude/skills/test/SKILL.md`): cierra el de la carpeta de los cambios (el worktree del ticket) y abre solo el juego (sin editor) ya en el punto de prueba, delante de todo. Decir que está abierto solo si `/test` lo confirma. El usuario no tiene que cambiar de rama ni copiar rutas: solo juega.
- Dar al usuario unos pasos breves para comprobar a mano que funciona en el juego: qué nivel jugar, qué hacer y qué debería verse.
