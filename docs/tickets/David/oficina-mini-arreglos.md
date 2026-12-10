# Tres mini arreglos de la oficina

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Tres detalles de la oficina que se ven mal: la luz de la barra de encima de la puerta da un salto, los rótulos de las teclas del panel de acceso de cerca están caídos hacia abajo, y el brillo del borde al girar sube de golpe justo antes de cambiar de vista.

## Qué hay que hacer
- **Barra de encima de la puerta:** al pasar el ratón, el tramo de luz pasa de azul a verde y acelera (de 40 a 120 px/s), pero salta de sitio. La causa es que su posición sale de `fmod(time * velocidad, …)` y, al cambiar la velocidad, la fase cambia de golpe. Hay que acumular la posición (sumar `velocidad × delta` cada frame) para que acelere desde donde está, sin saltar.
- **Teclas del panel de acceso de cerca (`AccessCloseUp`):** los rótulos están descentrados hacia abajo. `_draw_key` centra con `FONT.get_height()`, que cuenta el descendente. Hay que centrarlos de verdad en vertical (por el alto visible de las cifras y letras) en la cara de la tecla, sin dejar de bajar al pulsar.
- **Quitar el código `1337` rayado en la pared** debajo del panel de acceso (`SCRATCH` y `SCRATCH_TEXT` en `gen_left.py`): solo debe salir como easter egg en la pantalla de título. Hay que regenerar `left_static.png` con `make_office.py` (deja con `git restore` los PNG que solo cambien de bytes) y quitarlo de la lista de pistas en menu.md.
- **Brillo del borde al girar (`TurnEdges`):** ahora es tenue en reposo, más fuerte al acercar el ratón y sube más aún mientras carga el giro (`_charge × 0,8`). Ese último aumento sobra: mientras carga, el brillo se queda como al acercarse, sin subir justo antes de girar.

## Qué leer
- docs/design/menu.md › "Oficina" (filas `ExitDoor` y `AccessPanel`) y "Comportamiento" (giro de la silla y panel de acceso)
- scripts/main_menu/OfficeDoor.gd › `_draw_lights()`
- scripts/main_menu/AccessCloseUp.gd › `_draw_key()`
- scripts/main_menu/TurnEdges.gd › `_process` (`_charge`) y el cálculo de `strength`
- scripts/tools/office/gen_left.py › `SCRATCH`

## Archivos que toca
- scripts/main_menu/OfficeDoor.gd
- scripts/main_menu/AccessCloseUp.gd
- scripts/main_menu/TurnEdges.gd
- scripts/tools/office/gen_left.py, assets/sprites/office/left_static.png (y `OfficeLayout.gd` si lo regenera igual)
- docs/design/menu.md

## Cómo se prueba a mano
1. `/test` en la oficina, en la vista izquierda.
2. Poner el ratón sobre la puerta: el tramo de luz de la barra de encima se vuelve verde y acelera sin saltar de sitio. Al quitarlo frena sin saltar.
3. Pulsar el panel de acceso: los rótulos de las 12 teclas salen centrados. En la pared de debajo ya no está el `1337`.
4. Llevar el ratón al borde para girar: el brillo sube al acercarse y ya no aumenta más justo antes de girar.
