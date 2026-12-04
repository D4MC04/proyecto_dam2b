# El juego se cierra cuando muere la nave que cura el Mender

Estado: aceptada
Prioridad: alta
Modelo recomendado: sonnet
Esfuerzo recomendado: low

## Por qué
En el nivel 6, si muere la nave que el Mender está curando (por una habilidad o una torreta), el juego se cierra con "Invalid type in function '_can_heal' ... (previously freed)" en `Enemy.gd:246`.

## Qué hay que hacer
- En `_update_heal_beam()`, `_heal_target` puede apuntar a una nave ya liberada; al pasarla a `_can_heal(target: Enemy)` (parámetro tipado) Godot falla. Comprobar `is_instance_valid(_heal_target)` antes, y si no es válida, buscar otra con `_find_heal_target()`.
- Mirar si hay más sitios que usen `_heal_target` sin esa comprobación (`_set_heal_target()`, el rayo `HealBeam`).

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/enemigos.md › "Curación (Mender)"
- scripts/entities/Enemy.gd › `_update_heal_beam()`, `_can_heal()`, `_set_heal_target()`, `_find_heal_target()`

## Archivos que toca
- scripts/entities/Enemy.gd
- docs/design/enemigos.md

## Cómo se prueba a mano
1. Jugar el nivel 6 hasta que salga un Mender curando a otra nave.
2. Matar la nave curada con una habilidad o una torreta.
3. El juego no se cierra y el Mender pasa a curar a otra nave (o se queda sin rayo si no hay ninguna).
