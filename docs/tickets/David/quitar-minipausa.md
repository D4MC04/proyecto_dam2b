# Quitar la minipausa

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: low

## Por qué
La flecha del menú de pausa que lo pliega y deja ver el mapa con el juego parado sobra.

## Qué hay que hacer
- Quitar del menú de pausa la flecha (`FoldAnchor` y `FoldButton`) y la etiqueta plegada (`FoldedTag`), con su código en `PauseScreen` (`_set_folded`, `_folded`, `_on_folded_tag_gui_input` y sus referencias).
- Borrar `assets/ui/fold.png` y su `.import`. La propiedad `decorated` de `OverlayFrame` se queda: la usan otras pantallas.
- El resto de la pausa sigue igual: cursor, oscurecido, opciones y Escape.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/ui.md › "PauseMenu", y las menciones a `FoldButton` en "Botones" y a `FoldedTag` en "OverlayScreen"
- docs/design/art.md › "Icono de plegar"
- scripts/level_ui/PauseScreen.gd
- scenes/level_ui/PauseMenu.tscn

## Archivos que toca
- scripts/level_ui/PauseScreen.gd
- scenes/level_ui/PauseMenu.tscn
- assets/ui/fold.png (se borra)
- docs/design/ui.md, docs/design/art.md

## Cómo se prueba a mano
1. Entrar en un nivel y pausar con Escape: el menú sale sin la flecha de arriba a la derecha.
2. Abrir Opciones y volver, y pulsar Continuar: todo funciona como antes.
3. Pausar y quitar la pausa con Escape varias veces: el menú y el oscurecido salen y se van bien.
