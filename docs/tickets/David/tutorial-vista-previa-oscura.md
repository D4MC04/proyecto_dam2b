# En el tutorial, la vista previa de la torreta sale con su brillo normal

Estado: aceptada
Espera a: dialogos-flecha-y-salto
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Cuando NOVA pide colocar los tres cañones, la vista previa de la torreta sobre la casilla sale oscurecida por el foco del tutorial. Debería verse normal, como fuera del tutorial.

## Qué hay que hacer
- Que la vista previa de construir (`BuildManager._preview`: la torreta fantasma y su rango) no quede bajo el oscurecido de `TutorialHints`, o que el hueco del foco la deje ver entera, en todos los pasos con foco donde se puede construir.
- El resto del foco igual: todo lo demás oscuro y lo señalado con su borde.

## Qué leer
- docs/design/ui.md › "Tutorial del nivel de emergencia" (Foco)
- docs/design/torretas.md › el punto de la vista previa (`CanvasGroup`)
- scripts/level_ui/TutorialHints.gd › `_draw()`, `_draw_dim()`
- scripts/level/BuildManager.gd › `_preview`, `_ghost`

## Archivos que toca
- scripts/level_ui/TutorialHints.gd o scripts/level/BuildManager.gd
- docs/design/ui.md

## Cómo se prueba a mano
1. `/test` en `--level=emergency`.
2. Cuando NOVA pida colocar los cañones, pasar el ratón por las casillas con la torreta elegida.
3. La vista previa debería verse con su brillo normal (al 60 % de opacidad, como siempre), no oscurecida.
