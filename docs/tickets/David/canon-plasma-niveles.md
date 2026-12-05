# Familia del Cañón de plasma: los niveles 2 y 3 bajan un puesto y el 3 es nuevo

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · GIF (solo para el nivel 3 nuevo, en la fase 2)

## Por qué
El Cañón de plasma de nivel 1 es feo. El aspecto del nivel 2 (Cañón doble) pasa a ser el del nivel 1 y el del nivel 3 (Lanza dorada) el del nivel 2, cada uno con la paleta de su nuevo nivel, y luego se diseña un nivel 3 nuevo. Solo cambia lo visual: los stats de los tres niveles no cambian.

## Qué hay que hacer
Fase 1 (y parar a que el usuario dé el visto antes de la fase 2):
- Quitar el diseño actual del nivel 1.
- El nivel 1 pasa a tener el aspecto del Cañón doble actual (dos cañones), con la paleta azul del nivel 1 (la cian de ahora; confirmar con el usuario si quiere otro azul).
- El nivel 2 pasa a tener el aspecto de la Lanza dorada actual (tres lanzas), con la paleta verde del nivel 2.
- Rehacer con esto los sprites, iconos, animaciones de disparo (`fire_N`) y la transformación de 1 a 2, todo desde `scripts/tools/make_cannon_turrets.py`. Ajustar lo visual de los `TurretData` (bocas: `muzzle_offset`/`muzzle_offsets`) para que las balas salgan de los cañones nuevos. Ni daño, ni cadencia, ni alcance, ni coste.
- Enseñárselo al usuario en el juego y esperar su visto.

Fase 2 (tras el visto):
- Diseñar un nivel 3 nuevo, en oro (amarillo), siguiendo la skill `design` (bocetos primero), y su transformación de 2 a 3. Sin cambiar stats.

## Qué leer
- .claude/skills/design/SKILL.md y reglas.md
- docs/design/art.md › "Familia del cañón" (fila de la tabla de paletas y el punto de la lista)
- docs/design/torretas.md › "Mejora", "Animación de mejora" (`play_upgrade`) y "Bala" (bocas)
- scripts/tools/make_cannon_turrets.py

## Archivos que toca
- scripts/tools/make_cannon_turrets.py
- assets/sprites/turrets/turret/, turret_fusion/, turret_level3/ (generados)
- resources/sprite_frames/turret_cannon.tres, turret_fusion_cannon.tres, turret_level3_cannon.tres, turret_fusion_transform.tres, turret_level3_transform.tres (generados)
- resources/turret_data/turret.tres, turret_fusion.tres, turret_level3.tres (solo bocas, sprites e iconos)
- docs/design/art.md, docs/design/torretas.md

## Cómo se prueba a mano
1. `/test` en el nivel 1 con dinero de sobra.
2. Colocar un Cañón de plasma, dispararle a las naves y mejorarlo a 2 (y a 3 en la fase 2).
3. Debería verse el nivel 1 con dos cañones en azul, el 2 con tres lanzas en verde, la transformación sin saltos y las balas saliendo de cada cañón.
