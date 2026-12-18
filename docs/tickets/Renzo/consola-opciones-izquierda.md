# Consola de opciones a la vista izquierda

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · imagen

## Por qué
Desde que el monitor de estadísticas pasó junto a la vitrina, a la vista izquierda le sobra sitio. La consola de opciones va ahí, donde estaba el monitor, y la vista central se queda solo con lo de jugar (radar y Navedex).

## Qué hay que hacer
- Vista izquierda: poner la consola de opciones (`OptionsConsole`) donde estaba el monitor de estadísticas, junto a la puerta y el panel de acceso, recolocando estos si hace falta para que se vea equilibrado.
- Vista central: quitar la consola y repartir el hueco entre la mesa del radar y la tablet de la Navedex para que no quede vacío (la bandeja de la tablet hoy se centra entre las juntas de la consola: `TRAY` en `gen_center.py`).
- La consola sigue igual por dentro y con su zoom (`OptionsCloseUp`, `_set_options_zoom`), en su nuevo sitio. Revisar `RoomContinuation` / `_show_continuation` si queda cerca de un borde.
- Pasar los datos de `OfficeLayout.CENTER.opt` a `LEFT` regenerando con los scripts de `scripts/tools/office/` (no a mano).
- Tutorial de la oficina: `OPTIONS` pasa al lado izquierdo, con `DOOR`.
- David ya sabe que esto choca con su ticket `consola-opciones-oficina` (pospuesto): no tocar ese ticket.

## Qué leer
- docs/design/menu.md › "Oficina" (vistas, tabla de objetos, zoom a un objeto), "Tutorial de la oficina", "Consola de opciones"
- docs/design/art.md › "Oficina del menú"
- scripts/main_menu/OfficeLayout.gd › `CENTER.opt`, `LEFT`
- scripts/tools/office/gen_center.py › `build_options()`, `TRAY`; scripts/tools/office/gen_left.py
- scripts/main_menu/OptionsConsole.gd, scripts/main_menu/OptionsCloseUp.gd
- scripts/screens/MainMenu.gd › `_set_options_zoom`, `_show_continuation`
- scripts/main_menu/OfficeTutorial.gd › pasos `OPTIONS` y `DOOR`
- scenes/MainMenu.tscn › `Office/Views/CenterView`, `Office/Views/LeftView`

## Archivos que toca
- scripts/tools/office/gen_center.py, gen_left.py, pixkit.py
- assets/sprites/office/ (PNG regenerados de las vistas central e izquierda)
- scripts/main_menu/OfficeLayout.gd, OptionsConsole.gd, OptionsCloseUp.gd, ArchiveTablet.gd, OfficeTutorial.gd
- scripts/screens/MainMenu.gd
- scenes/MainMenu.tscn
- translations/textos.csv (si cambian los textos del tutorial)
- docs/design/menu.md, docs/design/art.md

## Cómo se prueba a mano
1. Abrir el juego y elegir una ranura (o `--office`).
2. Vista central: la mesa del radar y la tablet, sin consola ni hueco vacío.
3. Girar a la izquierda: la puerta, el panel de acceso y la consola de opciones. Pulsar la consola: se acerca y las opciones funcionan; Escape vuelve.
4. Con `--office-tutorial`: NOVA enseña la consola en el lado izquierdo.
