# Centrar las flechas de los botones de velocidad

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: low

## Por qué
En los niveles, los botones para cambiar de velocidad tienen las flechas de dentro descentradas.

## Qué hay que hacer
- Centrar bien la flecha dentro de cada botón de velocidad, en horizontal y en vertical. Es un ajuste: sin bocetos.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/ui.md › el punto de `SpeedRow`
- scenes/level_ui/Sidebar.tscn › `SpeedDownArrow` y `SpeedUpArrow`
- scripts/level_ui/Sidebar.gd › dónde se da estilo a esas flechas (lo comparten con las de oleada)

## Archivos que toca
- scenes/level_ui/Sidebar.tscn
- scripts/level_ui/Sidebar.gd
- docs/design/ui.md

## Cómo se prueba a mano
1. Entrar en cualquier nivel y mirar los botones de velocidad, en ×1, ×2 y ×4.
2. Las dos flechas deberían verse centradas en su botón.
