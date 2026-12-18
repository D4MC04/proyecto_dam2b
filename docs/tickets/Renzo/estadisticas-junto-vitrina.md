# Estadísticas junto a la vitrina

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · imagen

## Por qué
Los logros y las estadísticas son lo mismo (el progreso del jugador) y ahora están en vistas opuestas. Juntos en la vista derecha, uno al lado del otro, se ven de un vistazo.

## Qué hay que hacer
- Vista derecha: poner el monitor de estadísticas al lado de la vitrina de condecoraciones. Quitar los dos apliques de luz y lo que haga falta para que quepan y se vea bien (reducir o mover la vitrina y su peana si toca).
- El monitor sigue igual por dentro (`StatsPainter`) y con su zoom (`StatsCloseUp`), pero en su nuevo sitio. La vitrina sigue con sus medallas y sus fichas al pasar el ratón.
- Vista izquierda: sin el monitor, recolocar la puerta y el panel de acceso para que la pared no quede con un hueco vacío. No añadir nada nuevo.
- Mover los datos de `OfficeLayout.LEFT.stats` a `RIGHT` (y los LEDs del monitor), regenerando con `scripts/tools/office/make_office.py`, y recolocar las medallas si cambia la vitrina.
- Revisar lo que depende de la posición: `RoomContinuation` y `_show_continuation` en el zoom del monitor (ahora está en el borde de otra vista), y el tutorial de la oficina (`OfficeTutorial`: `STATS` pasa al lado derecho, junto a `MEDALS`; el lado izquierdo solo enseña `DOOR`).

## Qué leer
- docs/design/menu.md › "Oficina" (vistas izquierda y derecha, tabla de objetos, zoom a un objeto, tutorial)
- docs/design/art.md › "Oficina del menú"
- scripts/main_menu/OfficeLayout.gd › `LEFT`, `RIGHT`
- scripts/tools/office/make_office.py
- scripts/main_menu/StatsCloseUp.gd › `_ready()`
- scripts/main_menu/MedalCase.gd
- scripts/main_menu/OfficeTutorial.gd › pasos `STATS` y `MEDALS`
- scenes/MainMenu.tscn › `Office/Views/LeftView`, `Office/Views/RightView`, `StatsCloseUp`

## Archivos que toca
- scripts/tools/office/make_office.py
- assets/sprites/menu/office/ (PNG regenerados de las vistas izquierda y derecha)
- scripts/main_menu/OfficeLayout.gd
- scripts/main_menu/StatsCloseUp.gd
- scripts/main_menu/MedalCase.gd
- scripts/main_menu/OfficeTutorial.gd
- scripts/screens/MainMenu.gd
- scenes/MainMenu.tscn
- docs/design/menu.md, docs/design/art.md

## Cómo se prueba a mano
1. Abrir el juego y elegir una ranura con partida (o `--office --medals`).
2. Girar a la derecha: la vitrina y el monitor de estadísticas, uno al lado del otro, sin apliques.
3. Pasar el ratón por las medallas (sale su ficha) y pulsar el monitor (zoom a las estadísticas; Escape vuelve).
4. Girar a la izquierda: la puerta y el panel de acceso bien repartidos, sin hueco donde estaba el monitor.
