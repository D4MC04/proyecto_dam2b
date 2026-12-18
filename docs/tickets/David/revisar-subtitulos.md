# Revisar los subtítulos de la pantalla de título

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: low

## Por qué
David quiere repasar él mismo los subtítulos graciosos que salen bajo "ASTRO ARTILLERY".

## Qué hay que hacer
- **Los textos los cambia David, no el agente.** El agente prepara la rama y el worktree, y espera. No proponer ni retocar subtítulos.
- Cuando David lo pida, abrir el panel de balanceo de este worktree (`tools/balance/abrir-panel.cmd`), donde se editan en la pestaña Textos, y decirle cómo llegar.
- Cuando diga que ha terminado: reimportar el CSV y comprobar que solo han cambiado filas `TITLE_SUBTITLE_*`. Si ha añadido o quitado alguno, ajustar `StartScreen.SUBTITLE_COUNT` y la numeración.
- El `1337` (`TITLE_SUBTITLE_011`) es el easter egg: si cambia, avisar.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/menu.md › "Pantalla de inicio" (Título) y "Argumentos de arranque de prueba" (`--subtitle=N`)
- docs/CLAUDE-CODE.md › "Panel de balanceo" (pestaña Textos)
- scripts/screens/StartScreen.gd › `SUBTITLE_COUNT`, `_pick_subtitle()`

## Archivos que toca
- translations/textos.csv (y los `.translation` que genera)
- scripts/screens/StartScreen.gd (solo si cambia cuántos hay)
- docs/design/menu.md (solo si cambia cuántos hay)

## Cómo se prueba a mano
1. Abrir el juego varias veces, o con `--subtitle=N`: salen los subtítulos nuevos.
2. Los más largos caben en el ancho de la pantalla.
