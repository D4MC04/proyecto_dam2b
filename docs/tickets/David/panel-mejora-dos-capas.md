# Panel de balanceo: la animación de mejora vuelve a enseñar el cañón

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
Desde `mejora-sin-girar-canon` (#218), las animaciones de mejora del Cañón y del Lanzacohetes (`turret_fusion_transform`, `turret_level3_transform`, `rocket_launcher_fusion_transform`, `rocket_launcher_level3_transform`) van en dos animaciones del mismo `SpriteFrames`: `base` y `cannon`. La pestaña Sprites del panel de balanceo solo pinta una capa de la mejora, así que el cañón no se ve.

## Qué hay que hacer
- En `tools/balance/sprites.js` › `turretSlots()`, el hueco "Mejora" (`upgrade_frames`): si su `SpriteFrames` tiene las animaciones `base` y `cannon`, montarlo con dos capas, como el hueco "Torreta" (Base con `base` y Cañón con `cannon`, el cañón encima y sin girar). Si no las tiene (Tormenta, Lámpara de plasma y las que vengan con una sola hoja), dejarlo como ahora, con una capa en `default`.
- Comprobar que el recorte (`CROPPED_KINDS`), el selector de animación, el botón de reproducir y el "acabado" (`isFinished`) siguen funcionando con dos capas en la mejora.
- Actualizar en `docs/CLAUDE-CODE.md` › "Panel de balanceo" la línea de la pestaña Sprites si dice algo de la mejora.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/CLAUDE-CODE.md › "Panel de balanceo" (pestaña Sprites)
- docs/design/torretas.md › "Animaciones de construir, fusionar y vender" (las dos capas)
- tools/balance/sprites.js › `turretSlots()`, `buildFrames()`, `buildView()`, `isFinished()`
- resources/sprite_frames/turret_fusion_transform.tres (animaciones `base` y `cannon`)

## Archivos que toca
- tools/balance/sprites.js
- docs/CLAUDE-CODE.md

## Cómo se prueba a mano
1. Abrir `tools/balance/index.html` en Chrome o Edge, Abrir proyecto y ir a la pestaña Sprites.
2. En las filas del Cañón y del Lanzacohetes, reproducir la mejora a nivel 2 y a nivel 3: se ven la base y el cañón juntos, como en el juego.
3. En la Tesla, la mejora sigue viéndose como antes.
