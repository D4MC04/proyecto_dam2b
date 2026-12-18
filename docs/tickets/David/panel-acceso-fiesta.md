# Panel de acceso: sin marco en las teclas y fiesta directa

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
Con el código 1337 hay que salir del panel a mano para ver la fiesta, y luego esperar un minuto para repetirla. Además, las esquinas claras que salen al pasar el ratón por las teclas sobran.

## Qué hay que hacer
- Quitar las esquinas claras de la tecla que tiene el ratón encima. Se queda la mano del cursor y que se hunda al pulsarla.
- Al aceptar `1337`: sale "ACCESO CONCEDIDO", después el texto de modo fiesta, y entonces la vista se aleja sola del panel y empieza la fiesta. Si el jugador sale antes por su cuenta, la fiesta empieza igual al alejarse, y solo una vez.
- Cambiar el texto `ACCESS_RESULT_LIGHTS`, que hoy dice que salgas del panel para verlo.
- Sin espera entre fiestas: el código se puede poner las veces que se quiera. Si se repite con una en marcha, empieza de nuevo sin cortes raros en las luces ni en la bola. Borrar `LIGHT_SHOW_COOLDOWN`, `_party_ready_msec` y la clave `ACCESS_RESULT_COOLDOWN`.
- El logro Hacker sigue igual.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/menu.md › "Comportamiento" (panel de acceso y el código `1337`)
- scripts/main_menu/AccessCloseUp.gd › `_process()`, `show_result()`, `_draw_key()`
- scripts/screens/MainMenu.gd › `_on_access_code_accepted()`, `_close_access()`, `_light_show()`
- scripts/main_menu/DiscoBall.gd › `play()`

## Archivos que toca
- scripts/main_menu/AccessCloseUp.gd
- scripts/screens/MainMenu.gd
- scripts/main_menu/DiscoBall.gd (si hace falta para repetir)
- translations/textos.csv
- docs/design/menu.md

## Cómo se prueba a mano
1. En la oficina, abrir el panel de junto a la puerta y pasar el ratón por las teclas: no sale ningún marco.
2. Teclear 1337 y OK: sale el texto de modo fiesta, la vista se aleja sola y empieza la fiesta.
3. Volver a entrar enseguida y repetirlo varias veces: funciona siempre, sin mensaje de espera.
4. Teclear 1337 y pulsar Escape antes de que se aleje solo: la fiesta sale una vez.
