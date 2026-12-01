# El aviso de logro no tapa la barra derecha

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: low

## Por qué
El aviso de logro sale arriba a la derecha, sin fondo, encima de las pestañas de la barra del nivel, y apenas se lee.

## Qué hay que hacer
- En un nivel, que el aviso salga sobre el mapa, pegado a la barra derecha pero sin pisarla (12 px de hueco). Fuera del nivel (oficina y demás) se queda donde está.
- Darle el fondo oscuro de la interfaz (un estilo que ya exista, como `ClippedBoxStyle`) con el borde del color de la fase, para que se lea sobre asteroides y nieve.
- Varios avisos a la vez siguen apilados. No cambiar el texto, los 24 px, el tiempo ni que no reciba el ratón.
- Es un ajuste: sin bocetos.

## Qué leer
- docs/design/ui.md › "Barras: tablet física"
- scripts/autoloads/GameState.gd › `_make_toast_layer()`, `_show_toast()`

## Archivos que toca
- scripts/autoloads/GameState.gd
- docs/design/flujo.md o docs/design/ui.md, donde se describa el aviso

## Cómo se prueba a mano
1. Con una partida sin el logro de los poderes, abrir el nivel 5 y lanzar un poder.
2. El aviso debe verse sobre el mapa, con fondo, sin tapar las pestañas ni la barra.
