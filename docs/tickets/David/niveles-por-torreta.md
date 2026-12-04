# Cada torreta con sus niveles: Amplificador y Minero con 1, Rail con 2

Estado: aceptada
Espera a: rail-tres-niveles
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium

## Por qué
No todas las torretas van a tener 3 niveles. De momento, el Amplificador y el Minero tienen solo 1 y el Rail tiene 2.

## Qué hay que hacer
- Quitar los niveles 2 y 3 del Amplificador y del Minero. Sus assets propios pasan a `assets/pending/`, en la carpeta de torretas.
- Quitar el nivel 3 del Rail si sigue ahí. Repite el diseño del nivel 2, así que no se guarda nada en `assets/pending/`.
- Que el juego y el panel de balanceo acepten torretas de 1, 2 o 3 niveles, sin dar por hecho que todas tienen 3. Casos vistos:
  - `GameState`: el logro de mejorar todas las torretas pide `Navedex.TURRET_FILES.size()`, así que sería imposible. Tiene que contar solo las que se pueden mejorar.
  - `tools/balance/sprites.js`: columnas fijas para los tres niveles.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › "Mejorar (fusión)", "Amplificador" y "Minero"
- docs/design/art.md › "Assets pendientes"
- scripts/resources/TurretData.gd › `fusion` y `_update_fusion_cost()`
- scripts/autoloads/GameState.gd › `register_fusion()`, `knows_turret()` y los objetivos del logro `fusions`
- scripts/screens/Navedex.gd › `_select()`
- Grep de `fusion`, `level3` y `amplifier_level` en `scripts/` y `tools/balance/`

## Archivos que toca
- resources/turret_data/ › amplifier, miner y rail, con sus `_fusion` y `_level3`
- los recursos que solo usaban esos niveles (sprite_frames, collision_shapes, beam_data)
- assets/sprites/turrets/amplifier_fusion/ y miner_fusion/ (a assets/pending/)
- scripts/autoloads/GameState.gd
- tools/balance/
- translations/textos.csv
- docs/design/torretas.md y docs/design/art.md

## Cómo se prueba a mano
1. Colocar un Amplificador y un Minero: no debería salir el botón de mejorar.
2. Colocar un Rail y mejorarlo: en el nivel 2 ya no debería salir el botón.
3. Una torreta de 3 niveles, como el Cañón de plasma, se mejora como siempre.
4. En la Navedex, cada torreta enseña solo los niveles que tiene.
