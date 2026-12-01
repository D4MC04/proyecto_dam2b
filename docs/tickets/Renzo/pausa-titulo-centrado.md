# Centrar el título de la pausa

Estado: aceptada
Prioridad: baja
Modelo recomendado: haiku
Esfuerzo recomendado: low

## Por qué
"PAUSA" comparte fila con el cursor "_". Cuando el cursor se apaga, el título se ve a la izquierda del centro de los botones.

## Qué hay que hacer
- Reservar a la izquierda del título el mismo ancho que ocupa el cursor, para que "PAUSA" quede siempre centrada y el cursor cuelgue a su derecha. También en inglés ("PAUSE").
- El panel no cambia de tamaño al parpadear. No tocar el botón de plegar ni la etiqueta plegada.
- Es un ajuste: sin bocetos.

## Qué leer
- docs/design/ui.md › "PauseMenu"
- scripts/level_ui/PauseScreen.gd › `_add_cursor()`

## Archivos que toca
- scripts/level_ui/PauseScreen.gd
- docs/design/ui.md

## Cómo se prueba a mano
1. Pausar cualquier nivel: "PAUSA" queda centrada sobre los botones, con el cursor encendido y apagado.
2. Cambiar a inglés y comprobar lo mismo.
