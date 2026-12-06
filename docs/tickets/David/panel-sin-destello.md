# El panel izquierdo cambia de contenido sin destello

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Cada vez que la ficha del panel izquierdo cambia de contenido sale un destello cian que molesta. El contenido debe cambiar sin ningún destello.

## Qué hay que hacer
- Quitar el destello de escáner de la ficha: el nodo `ScanFlash` de `InfoPanel` y `_flash()` (con `FLASH_FRAMES` y `_flash_id`), y su llamada en `show_inspected()`.
- Comprobar que el contenido cambia de golpe, sin otro parpadeo.
- Quitarlo de docs/design/ui.md.

## Qué leer
- docs/design/ui.md › la parte de la barra lateral donde salen `Screen` y `ScanFlash`
- scripts/level_ui/InfoPanel.gd › `show_inspected()` y `_flash()`

## Archivos que toca
- scripts/level_ui/InfoPanel.gd
- la escena de `InfoPanel` (nodo `ScanFlash`)
- docs/design/ui.md

## Cómo se prueba a mano
1. `/test` en el nivel 1.
2. Pulsar varias torretas de la tienda, una torreta del mapa y una nave.
3. La ficha de la izquierda debería cambiar de contenido sin ningún destello.
