# Panel de balanceo: tope por golpe de la Damper

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: low

## Por qué
El panel enseña el blindaje de la Shell (`armor`), pero no el máximo que puede quitarle un golpe a la Damper (`max_hit`), así que ese número solo se cambia a mano en su `.tres`.

## Qué hay que hacer
- Añadir en la pestaña Enemigos una columna editable para `max_hit`, igual que la de «Blindaje» (`armor`).

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- tools/balance/enemies.js › `enemyColumn("armor", ...)` y la función `enemyColumn`

## Archivos que toca
- tools/balance/enemies.js

## Cómo se prueba a mano
1. Abrir `tools/balance/index.html`, pulsar **Abrir proyecto** y elegir la carpeta del ticket.
2. En la pestaña Enemigos, la Damper debería tener 25 en la columna nueva.
3. Cambiarlo y guardar: debería cambiar solo `max_hit` en `resources/enemy_data/damper.tres`.
