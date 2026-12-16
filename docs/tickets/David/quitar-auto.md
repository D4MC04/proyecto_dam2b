# Quitar el modo AUTO de las oleadas

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
El usuario no quiere el modo AUTO en el juego: las oleadas se lanzan siempre a mano, con INICIAR o su atajo.

## Qué hay que hacer
- Quitar el botón AUTO de la barra. INICIAR y la velocidad siguen como están, sin dejar un hueco en su sitio.
- Quitar el atajo de la tecla A (acción `toggle_auto`).
- Quitar la lógica: `auto_waves`, `auto_waves_changed`, la cuenta atrás y `AUTO_WAVE_DELAY` en `Spawner`, y todo lo que la usa en `Sidebar`, `LevelUI` y `TutorialHints` (`Action.TOGGLE_AUTO` y el apagado de AUTO al acabar la oleada 1).
- La velocidad usa los colores de AUTO (`AUTO_ON_*`): conservarlos con otro nombre, sin que cambie su aspecto.
- `assets/ui/wave_auto.png` ya no lo usa nadie: a `assets/pending/`.
- Quitar AUTO de la documentación, incluida la regla de "Decidido" de DESIGN.md: las oleadas siguen sin solaparse, pero la siguiente solo se lanza con el botón o su atajo.

## Qué leer
- docs/DESIGN.md › "Visión general" y "Decidido"
- docs/design/niveles.md › "Modo AUTO" y la lista de señales del `Spawner`
- docs/design/ui.md › "LevelUI" (atajos de teclado), "Tutorial del nivel de emergencia" (bloqueo de acciones) y "Pestaña Oleadas" (Controles)
- scripts/level/Spawner.gd, scripts/level_ui/Sidebar.gd, LevelUI.gd y TutorialHints.gd: buscar `auto_wave`, `toggle_auto` y `AUTO_`

## Archivos que toca
- scripts/level/Spawner.gd
- scripts/level_ui/Sidebar.gd, LevelUI.gd y TutorialHints.gd
- scenes/level_ui/Sidebar.tscn
- project.godot
- assets/ui/wave_auto.png
- docs/DESIGN.md, docs/design/niveles.md, ui.md, menu.md y art.md

## Cómo se prueba a mano
1. Jugar un nivel: en la barra solo están INICIAR y la velocidad, y la tecla A no hace nada.
2. Limpiar una oleada y esperar: la siguiente no sale hasta pulsar INICIAR (o Intro / Espacio).
3. Cambiar la velocidad: en ×2 y ×4 se pone ámbar, como antes.
4. Jugar el nivel de emergencia: el tutorial funciona igual.
