# Solo una torreta seleccionada a la vez: la de la tienda o la colocada

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
Al hacer clic en una torreta colocada con otra elegida en la tienda, quedan las dos seleccionadas: se ve la ficha de una y el botón encendido de la otra, y no se sabe qué hará el siguiente clic. Viene de `LevelState.inspect_placed()`, que no suelta `selected_turret`.

## Qué hay que hacer
- Primero, confirmarlo en el juego y buscar en docs/design si se dejó así a propósito. Si es a propósito, parar y preguntar.
- Al seleccionar una torreta colocada, soltar la de la tienda (botón apagado y vista previa oculta).
- Al elegir una torreta de la tienda, soltar la colocada, si no lo hace ya.
- Respetar el tutorial: no soltar la torreta de la tienda en un paso que no permita `RELEASE_TURRET`.
- No cambiar que se puedan colocar varias torretas seguidas sin volver a elegirlas.

## Qué leer
- docs/design/ui.md › "TurretButton", "TurretActions (mejorar y vender)" y "Tutorial del nivel de emergencia" (bloqueo de acciones)
- scripts/level/LevelState.gd › `selected_turret`, `inspect_placed()`
- scripts/level/BuildManager.gd › `_try_place()`, `_deselect_all()`
- scripts/level_ui/LevelUI.gd › `_on_turret_selected()`

## Archivos que toca
- scripts/level/LevelState.gd
- scripts/level/BuildManager.gd
- docs/design/ui.md

## Cómo se prueba a mano
1. En el nivel 2, elegir una torreta de la tienda y hacer clic en otra ya colocada: el botón de la tienda se apaga y queda solo la ficha de la colocada.
2. Elegir otra de la tienda: se suelta la colocada.
3. Colocar tres seguidas sin volver a la tienda: sigue funcionando.
4. El tutorial del nivel de emergencia se completa entero.
