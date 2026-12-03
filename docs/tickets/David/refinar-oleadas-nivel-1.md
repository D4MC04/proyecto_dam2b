# Refinar las oleadas del nivel 1

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Las oleadas 1-8 del nivel 1 funcionan, pero su diseño es algo repetitivo y reglamentario: le faltan mixups. La 9 no convence y la 10 es un placeholder.

## Qué hay que hacer
- **Oleadas 1 a 8**: el usuario las considera prácticamente perfectas. Solo mini arreglos, y solo donde de verdad aporten (sobre todo algún mixup que rompa la repetición). Si una está bien, no se toca.
- **Oleada 9**: arreglarla. Repite el truco del Streak al inicio y al final, que ya hace la 8, y ya no cuela. También se siente repetitiva.
- **Oleada 10**: diseñarla entera. Lo que hay ahora es un placeholder (una copia de la 8).
- Seguir la skill de diseño de oleadas (`.claude/skills/waves/`; si en la rama aún no está renombrada, `.claude/skills/oleadas/`).

## Qué leer
- `SKILL.md` y `reglas.md` de la skill de oleadas, y lo que pide leer su apartado 1
- docs/design/niveles.md › "Datos de nivel" y el punto "Nivel 1 a mano"

## Archivos que toca
- resources/wave_data/level_1.tres y level_1_2.tres a level_1_8.tres (oleadas 1-8; el orden es el de `waves` en resources/level_data/level_1.tres)
- resources/wave_data/level_1_11.tres (oleada 9)
- resources/wave_data/level_1_12.tres (oleada 10)
- docs/design/niveles.md

## Cómo se prueba a mano
1. Jugar el nivel 1 entero.
2. Las oleadas 1-8 deberían sentirse como antes, con algún cambio pequeño que sorprenda.
3. La 9 no debería repetir el truco del Streak de la 8.
4. La 10 debería ser la prueba final: la más difícil y la más larga del nivel.
