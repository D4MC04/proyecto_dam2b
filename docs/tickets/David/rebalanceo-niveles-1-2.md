# Rebalancear las oleadas de los niveles 1 y 2

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Las oleadas de los niveles 1 y 2 se diseñaron contando con los +25 € de cada oleada perfecta, que ya no existen: si juegas un poco mal al principio no escalas y acabas perdiendo. Además, desde entonces todas las torretas con cañón giran a 300 °/s (antes algunas giraban más despacio) y el Rail está muy mejorado, lo que cambia sobre todo el nivel 2. Ganar yendo justo tiene que ser posible: no hace falta jugar perfecto ni ir a por las 3 estrellas.

## Qué hay que hacer
- Rehacer el equilibrio de las oleadas (y el dinero inicial si hace falta) de los niveles 1 y 2 teniendo en cuenta los tres cambios: ya no hay +25 € por oleada perfecta, el giro es de 300 °/s para todas las torretas con cañón y el Rail está mejorado.
- Objetivo: el nivel tiene que poder ganarse aunque la estación reciba algo de daño al principio. No diseñar al límite para quien lo juega perfecto.
- No cambiar la vida de la estación ni los stats de torretas o naves. Si con las oleadas no se consigue que se pueda ganar razonablemente habiendo recibido daño, parar y decírselo al usuario (podría subir la vida de la estación).
- Las oleadas se cambian como dice la skill `waves` (panel de balanceo o sus `.tres`, no `make_waves.gd`).

## Qué leer
- .claude/skills/waves/SKILL.md y su reglas.md
- docs/design/niveles.md › "Datos de nivel" y "Dificultad frente a dinero"
- docs/design/torretas.md › "Balance de costes" (el Rail) y la fila de `turn_speed` (`TurretAim`)

## Archivos que toca
- resources/wave_data/level_1*.tres, resources/wave_data/level_2*.tres
- resources/level_data/level_1.tres, resources/level_data/level_2.tres (solo si cambia el dinero inicial)
- docs/design/niveles.md (si cambia algo de lo que describe)

## Cómo se prueba a mano
1. `/test` en el nivel 1 (sin dinero extra).
2. Jugar dejando pasar alguna nave en las primeras oleadas.
3. Debería poder ganarse igualmente, aunque sea justo. Repetir con el nivel 2, probando el Rail.
