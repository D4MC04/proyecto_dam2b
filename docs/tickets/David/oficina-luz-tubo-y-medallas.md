# Oficina: luz del tubo en la vista de la puerta y medallas

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
El destello con estela que recorre el tubo de luz de la vista central (el que pasa por debajo de las abrazaderas) también aparece en la vista de la puerta, donde no hay tubo, y se ve muy mal. En la vitrina de logros, el ratón no cambia a la mano al pasar por una medalla, y la cinta no sigue el metal de la medalla.

## Qué hay que hacer
- **Luz del tubo:** averiguar por qué el destello de `OfficeLights` (`_strip`, `CENTER.strip`) se ve en la vista izquierda: si se pinta fuera de su vista, si otra luz se pinta con datos del centro, o si se ve al girar. Que solo salga en el tubo de la vista central. Comprobar también la vista derecha (vitrina).
- **Medallas:** con el ratón encima de una medalla, el cursor es la mano, como en el resto de objetos de la oficina. Ahora `MedalCase` fuerza la flecha. Fuera de las medallas sigue la flecha.
- **Cinta de la medalla:** que la cinta también se tiña del metal de la fase (bronce, plata u oro), igual que el disco. Ahora `AchievementTint.tint` deja sin tocar las filas de la cinta (`RIBBON_ROWS`). Las medallas sin conseguir se quedan como están.

## Qué leer
- docs/design/menu.md › "Oficina" (nodos `Lights` y fila `MedalCase`)
- scripts/main_menu/OfficeLights.gd › `_ready`, `_draw` y el dibujo del destello (`_strip`)
- scripts/main_menu/MedalCase.gd › `mouse_default_cursor_shape`, `_medal_at` (o la función de la medalla bajo el ratón), `RIBBON_ROWS`
- scripts/main_menu/AchievementTint.gd › `tint()`

## Archivos que toca
- scripts/main_menu/OfficeLights.gd
- scripts/main_menu/MedalCase.gd
- scripts/main_menu/AchievementTint.gd
- docs/design/menu.md

## Cómo se prueba a mano
1. `/test` con una partida con logros (o `--office`).
2. Girar a la vista de la puerta: ya no aparece el destello del tubo. Girar a la vitrina: tampoco.
3. En la vitrina, pasar el ratón por una medalla: sale la mano. Las conseguidas tienen la cinta del color de su metal (bronce, plata u oro).
