# Clic fuera de la Navedex o de Sectores los cierra

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
En la consola de opciones, el monitor de stats y el panel de acceso, un clic fuera de lo acercado te saca. En la Navedex y en la mesa de Sectores no pasa: hay que cerrarlos con Volver o Escape.

## Qué hay que hacer
- Navedex: un clic izquierdo fuera del terminal (el marco que pinta `Navedex._draw`) emite `back_pressed`, como hace `OptionsCloseUp` fuera de su cuerpo.
- Sectores: un clic izquierdo fuera de la mesa de cerca (`SectorsCloseUp.get_body_rect()`) cierra con `_close_sectors()` (lo mismo que Escape). Clics dentro (contactos del radar, ficha, DESPLEGAR / REPETIR) siguen igual.
- No cerrar mientras hay zoom en marcha (`_zooming`) ni con el tutorial de la oficina activo si este bloquea Escape.
- Actualizar docs/design/menu.md donde dice cómo se cierran.

## Qué leer
- docs/design/menu.md › "Comportamiento" (**Mesa del radar**, **Consola de opciones** y el punto de `_open_panel`) y "Navedex" › **Terminal**
- scripts/main_menu/OptionsCloseUp.gd › `_gui_input()` (cómo detecta el clic fuera)
- scripts/screens/Navedex.gd › `back_pressed`, `_draw()`
- scripts/main_menu/SectorsCloseUp.gd › `get_body_rect()`
- scripts/screens/MainMenu.gd › `_close_panel()`, `_close_sectors()`

## Archivos que toca
- scripts/screens/Navedex.gd
- scripts/main_menu/SectorsCloseUp.gd o scripts/screens/MainMenu.gd
- docs/design/menu.md

## Cómo se prueba a mano
1. `/test` en la oficina.
2. Abrir la Navedex (tablet) y hacer clic fuera del terminal: se cierra con el zoom inverso. Clic dentro (pestañas, carrusel): no se cierra.
3. Abrir Sectores (mesa del radar) y hacer clic fuera de la mesa: se cierra. Clic en un contacto o en DESPLEGAR: funciona como siempre.
