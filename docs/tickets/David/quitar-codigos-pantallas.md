# Quitar los códigos de adorno de las pantallas y dejar solo el 1337

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
Hay textos sueltos en las pantallas ("MK3", "TERM-0451", "7355") que no aportan nada. El panel de acceso se queda con un solo código, el 1337.

## Qué hay que hacer
- Quitar el "MK3" del pie de la barra izquierda del nivel (`ScanFooter` y su `ModelLabel`), sin que se descoloque el resto de la barra.
- Quitar el "TERM-0451" de la pantalla de stats.
- Quitar el fallo de la pantallita de la consola de opciones que enseña "7355" cada 9 s (y `GLITCH_PERIOD` y `GLITCH_TIME`).
- Panel de acceso: quitar los códigos `0451` y `7355`; dejan de valer y dan "DENEGADO". Solo queda `1337`.
- `1337` activa la fiesta como ahora y además da el logro Hacker (`GameState.unlock_hacker()`), también si la fiesta está recargándose.
- Borrar lo que se queda sin uso: `CODE_MONEY`, `CODE_HACKER`, `CODE_BONUS_MONEY`, `use_code()`, `used_codes`, `bonus_money` y sus funciones en `GameState`, su suma en `Level.setup`, y las claves `ACCESS_RESULT_MONEY`, `ACCESS_RESULT_USED` y `ACCESS_RESULT_HACKER`. Las partidas guardadas que traigan esos datos tienen que seguir cargando.
- No tocar la ficha cifrada de las naves sin descubrir de la Navedex (`NavedexCipher`) ni el subtítulo "1337" de la pantalla de título.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/menu.md › "Comportamiento" (panel de acceso), "Logros" (fila `hacker`) y "Consola de opciones"
- docs/design/ui.md › "Barras: tablet física" (pies) e "InfoPanel (ficha)"
- docs/design/art.md › la fila del pie "MK3"
- scenes/level_ui/InfoPanel.tscn › `ScanFooter`
- scripts/main_menu/StatsPainter.gd › `draw()`
- scripts/main_menu/OptionsCloseUp.gd › `_draw_lcd()`
- scripts/main_menu/AccessCloseUp.gd › constantes `CODE_*` y `CODES`
- scripts/screens/MainMenu.gd › `_on_access_code_accepted()`
- scripts/autoloads/GameState.gd › `use_code()`, `add_bonus_money()`, `take_bonus_money()`, `unlock_hacker()`, y cargar, guardar y reiniciar
- scripts/level/Level.gd › `setup()`

## Archivos que toca
- scenes/level_ui/InfoPanel.tscn
- scripts/main_menu/StatsPainter.gd
- scripts/main_menu/OptionsCloseUp.gd
- scripts/main_menu/AccessCloseUp.gd
- scripts/screens/MainMenu.gd
- scripts/autoloads/GameState.gd
- scripts/level/Level.gd
- translations/textos.csv
- docs/design/menu.md, docs/design/ui.md, docs/design/art.md (y docs/design/niveles.md o flujo.md si nombran el dinero extra)

## Cómo se prueba a mano
1. En la oficina, abrir la pantalla de stats: abajo a la izquierda ya no pone "TERM-0451".
2. Abrir la consola de opciones y esperar más de 10 s sin el ratón encima de ningún mando: la pantallita sigue en "OPCIONES", sin números.
3. En el panel de acceso de junto a la puerta, teclear 0451 y 7355: los dos dan "DENEGADO".
4. Teclear 1337 con una partida sin el logro Hacker: sale el aviso del logro y, al alejarse del panel, empieza la fiesta.
5. Entrar en un nivel: el pie de la barra izquierda ya no pone "MK3" y la barra se ve bien.
