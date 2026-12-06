# Bug: la torreta no se ve mientras se construye si el ratón está encima

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Al colocar una torreta (y puede que al mejorarla), si el ratón se queda encima no se ve el holograma de construcción y la torreta aparece de golpe al acabar. Antes no pasaba.

## Qué hay que hacer
- Reproducirlo: colocar una torreta y dejar el ratón encima; mejorar una que use el holograma (sin `upgrade_frames`) y una con transformación, con el ratón encima.
- Causa probable: desde `torreta-transparencia-conjunto` (#255), durante el holograma la torreta entera se pinta como grupo de canvas (`Turret._set_canvas_group`), y con el ratón encima `_draw()` dibuja el rango en el propio nodo de la torreta (`_hovered`). Ese dibujo entra en el grupo y rompe el holograma. Confirmarlo antes de arreglarlo.
- Arreglarlo sin perder lo de #255 (la placa no se ve a través del cañón) ni el rango al pasar el ratón: por ejemplo, que el rango no entre en el grupo (dibujarlo en un nodo aparte, fuera del grupo) o lo que resulte más limpio.
- Revisar que con «mostrar rango» activado en opciones tampoco pase.

## Qué leer
- docs/design/torretas.md › el punto de `Turret.play_build()` (holograma) y el del rango con el ratón encima
- scripts/entities/Turret.gd › `play_build()`, `_set_canvas_group()`, `_draw()`, `_process()` (`_hovered`), `play_upgrade()`
- resources/shaders/hologram_build.gdshader

## Archivos que toca
- scripts/entities/Turret.gd
- resources/shaders/hologram_build.gdshader (si hace falta)
- docs/design/torretas.md

## Cómo se prueba a mano
1. `/test` en el nivel 1 con dinero de sobra.
2. Colocar una torreta sin mover el ratón de encima: el holograma debería verse subir como siempre.
3. Mejorarla con el ratón encima: igual. Repetir con «mostrar rango» activado.
