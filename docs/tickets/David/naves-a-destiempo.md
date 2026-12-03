# Naves que salen a destiempo dentro de su grupo

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
En un grupo (por ejemplo, de 5 naves), a veces una va algo más atrás de lo que debería. El grupo deja de verse uniforme y queda muy mal.

## Qué hay que hacer
- Reproducirlo, encontrar la causa y arreglarla: las naves de un grupo tienen que ir siempre a la misma distancia, también en ×2 y ×4.
- Pista sin comprobar: `Spawner._process()` saca la nave en el primer frame en que ya le toca, pero siempre en el avance 0. Si ese frame llega tarde (un tirón o la velocidad ×4), la nave empieza retrasada y ya no lo recupera.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/niveles.md › "Spawner"
- scripts/level/Spawner.gd › `_process()`, `_spawn()` y `_spawn_enemy()`
- scripts/resources/WaveData.gd › `get_entries()`
- scripts/entities/Enemy.gd › `_process()`

## Archivos que toca
- scripts/level/Spawner.gd
- scripts/entities/Enemy.gd (solo si la causa está ahí)
- docs/design/niveles.md

## Cómo se prueba a mano
1. Jugar varias oleadas del nivel 1 en ×1 y en ×4.
2. Las naves de cada grupo deberían ir siempre igual de separadas.
