# Una sola velocidad de giro para todas las torretas con cañón

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
Cada torreta guarda su propia velocidad de giro, aunque ya es la misma en todas. Tiene que ser un solo valor, no un stat de cada torreta.

## Qué hay que hacer
- Todas las torretas que giran el cañón usan la misma velocidad de giro: 300 °/s de momento, guardada en un solo sitio.
- Quitar `turn_speed` de `TurretData` y de los `.tres` de las torretas.
- En el panel de balanceo, quitar la columna «Giro» y poder editar ese valor único.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › "Apuntado" y "Datos"
- scripts/entities/Turret.gd › los usos de `data.turn_speed` y `aims_cannon()`
- scripts/resources/SpawnSpacing.gd y su uso en tools/balance/ (ejemplo de valor compartido que edita el panel)
- tools/balance/turrets.js › `turretColumn("turn_speed", ...)`

## Archivos que toca
- scripts/resources/TurretData.gd
- scripts/entities/Turret.gd
- resources/turret_data/ (las que llevan `turn_speed`) y el recurso nuevo con el valor común
- tools/balance/
- docs/design/torretas.md

## Cómo se prueba a mano
1. Jugar un nivel con varias torretas con cañón: giran igual que ahora.
2. Cambiar el valor en el panel de balanceo, guardar y jugar: cambian todas a la vez.
