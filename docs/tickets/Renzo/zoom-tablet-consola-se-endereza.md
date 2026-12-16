# Zoom a la tablet y a la consola de opciones que se endereza, como el del radar

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium

## Por qué
Al pulsar la tablet (Navedex) o la consola de opciones en la oficina, la cámara se acerca con el objeto tumbado y, al final, el panel de cerca aparece de golpe con un fundido: parece que salta. La mesa del radar ya lo hace bien: a mitad del zoom cambia a su versión de cerca con la misma forma tumbada y se va enderezando hasta verse de frente. La tablet y la consola tienen que hacer lo mismo.

## Qué hay que hacer
- Pasar `_set_tablet_zoom` y `_set_options_zoom` (`MainMenu.gd`) del zoom "con fundido" al "con cambio en marcha" de la mesa del radar (`_set_radar_zoom`, `SECTORS_SWAP_AT`, `tilt`): pronto en el zoom, el panel de cerca sustituye al objeto de la oficina dibujado con su misma forma en trapecio, sin fundido, y se endereza poco a poco hasta quedar de frente al acabar. Reutilizar lo del radar, no hacer otro sistema.
- La escala final puede ser distinta en x y en y, como en el radar, para que no se vea chafado.
- El zoom de vuelta (Escape, "Volver", clic fuera) hace lo mismo al revés.
- Que no se note ningún salto ni cambio brusco de tamaño o de posición en el momento del cambio.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/menu.md › "Comportamiento": "Zoom a un objeto", "Mesa del radar" y "Consola de opciones"
- scripts/screens/MainMenu.gd › `_set_radar_zoom`, `_set_tablet_zoom`, `_set_options_zoom`
- scripts/main_menu/ArchiveTablet.gd y la escena/script de `OptionsCloseUp` (cómo pintar su forma tumbada)

## Archivos que toca
- scripts/screens/MainMenu.gd
- scripts/main_menu/ArchiveTablet.gd / el panel de cerca de la Navedex
- el script de `OptionsCloseUp`
- docs/design/menu.md

## Cómo se prueba a mano
1. Abrir la oficina (`--office`).
2. Pulsar la tablet de la mesa: la cámara se acerca y la tablet se endereza sin saltos hasta quedar la Navedex de frente. Volver.
3. Lo mismo con la consola de opciones.
4. Comparar con la mesa del radar: debería sentirse igual.
