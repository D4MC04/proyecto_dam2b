# Mejorar el panel de sectores

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
El panel de sectores (radar y ficha) se puede mejorar. Los cambios concretos los dicta David en el chat del ticket antes de empezar.

## Qué hay que hacer
- **Hablarlo primero:** al empezar, resumir en pocas líneas cómo es hoy el panel y esperar a que David diga los cambios. No proponer plan ni opciones, ni tocar nada hasta entonces.
- Hacer solo los cambios que diga. Si son un diseño visual, decidir con él los bocetos (skill `design`).

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/menu.md › "Radar de sectores" (con "Ficha") y, en "Comportamiento", lo de la mesa del radar
- scripts/level_ui/SectorRadar.gd y scripts/level_ui/SectorCard.gd
- scenes/MainMenu.tscn › `LevelSelectionScreen` y `SectorsCloseUp`

## Archivos que toca
Depende de lo que pida David; en principio:
- scripts/level_ui/SectorRadar.gd
- scripts/level_ui/SectorCard.gd
- scripts/main_menu/SectorsCloseUp.gd
- scenes/MainMenu.tscn
- docs/design/menu.md

## Cómo se prueba a mano
1. Lanzar el juego, llegar a la oficina y pulsar la mesa del radar.
2. Seleccionar varios sectores y desplegar en uno.
3. Deberían verse los cambios acordados, y el radar, la ficha y la entrada al nivel seguir funcionando.
