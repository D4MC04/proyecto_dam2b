# El marco rojo sale a la vez que el rojo de la barra de vida

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: low

## Por qué
El marco rojo de vida baja no sale al llegar a 25 de vida, y va por su cuenta respecto al rojo de la barra de la estación.

## Qué hay que hacer
- El marco rojo aparece al bajar a 25 de vida (25 incluido; hoy hace falta bajar de 25).
- Enlazarlo con el rojo de la barra de vida de la estación: los dos salen de la misma comprobación, para que nunca se desincronicen aunque luego cambien los números.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/ui.md › "Vida de la estación"
- scripts/level_ui/LevelUI.gd › `LOW_HEALTH_FRACTION` y `_update_low_health_vignette()`
- scripts/level_ui/Sidebar.gd › `STATION_DANGER_FRACTION` y `set_station_health()`

## Archivos que toca
- scripts/level_ui/LevelUI.gd
- scripts/level_ui/Sidebar.gd
- docs/design/ui.md

## Cómo se prueba a mano
1. Jugar un nivel y dejar pasar naves hasta que la estación baje a 25 de vida.
2. El marco rojo y el rojo de la barra deberían salir a la vez.
