# Diseñar las oleadas del nivel 3

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Las oleadas del nivel 3 son anteriores a las reglas de la skill `waves`, y el mapa tiene ahora los asteroides de torreta en otros sitios (18 en vez de 17).

## Qué hay que hacer
- **Antes de empezar, pedir al usuario sus directrices** (las da él en el chat) y esperar. Después, resumirlas y esperar su visto bueno. No proponer oleadas, naves ni opciones antes.
- Diseñar las oleadas con la skill `waves`. Si una directriz del usuario choca con una regla de la skill, manda la directriz, y se le dice en una línea.
- Simular con el motor del juego y con los números del usuario: su balance de la Minigun, de la Damper y de la Shell está sin commitear en la carpeta principal (`C:\Users\David\Documents\Astro Artillery\resources\`: `turret_data/minigun*.tres`, `bullet_data/minigun*_bullet.tres`, `collision_shapes/minigun*.tres`, `enemy_data/damper.tres` y `shell.tres`). Copiarlos al worktree solo para simular y no commitearlos.
- No tocar el mapa, los caminos ni los números de torretas y naves.

## Qué leer
- .claude/skills/waves/SKILL.md y reglas.md
- docs/design/niveles.md › "Datos de nivel", "Generador de oleadas" (los puntos del nivel 3) y "Mapas de los niveles" (fila del nivel 3)
- resources/level_data/level_3.tres, resources/wave_data/level_3*.tres y resources/map_data/level_3.txt

## Archivos que toca
- resources/wave_data/level_3*.tres
- resources/level_data/level_3.tres (lista de oleadas y, si toca, dinero inicial)
- docs/design/niveles.md
- .claude/skills/waves/reglas.md (lo que se aprenda)

## Cómo se prueba a mano
1. Jugar el nivel 3 desde la oleada 1 con su dinero normal.
2. Se cumplen las directrices del usuario, el nivel se puede ganar y no se gana sin pensar.
3. En el panel de balanceo, pestaña Niveles, salen las oleadas nuevas.
