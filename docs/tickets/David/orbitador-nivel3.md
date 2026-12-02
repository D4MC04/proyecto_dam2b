# Orbitador: diseño del nivel 3

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · GIF

## Por qué
El nivel 3 del Orbitador ("Cinturón III") es provisional: usa los sprites y el ataque del Cinturón. Le falta su propio aspecto.

## Qué hay que hacer
- Diseñar el aspecto del nivel 3 partiendo del Cinturón (nivel 2), con las reglas de `.claude/skills/mejora/SKILL.md` (silueta nueva, más brusca que el nivel 2, sprites a 32x32, `docs/design/art.md`) y la skill `design`: 3 bocetos en GIF, el usuario elige uno.
- **Solo el aspecto**: emisor, base, cargas en órbita e impacto. Las mecánicas del nivel 2 y del 3 se cambian después en `orbitador-mecanicas`, así que aquí los números y el ataque del nivel 3 se quedan como están (los de `orbit_data/orbiter_level3.tres`). Esto se aparta a propósito de la regla de `/mejora` de que el nivel 3 va siempre con mecánicas.
- Sin animación de transformación: va en `orbitador-transformaciones`.
- Implementar el elegido: sprites en `assets/sprites/turrets/orbiter_level3/`, sus `SpriteFrames` (`resources/sprite_frames/orbiter_level3*.tres`) y `resources/turret_data/orbiter_level3.tres` apuntando a ellos. Si se generan con código, ampliar `scripts/tools/make_orbiter.gd` o hacer un generador nuevo al lado. Nombre definitivo si el usuario lo da (`TURRET_ORBITER_LEVEL3_NAME` en `translations/textos.csv`).
- El nivel 1 y el 2 no cambian.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › "Mejorar (fusión)" (fila del Cinturón y "Nivel 3 (provisional)", fila Cinturón III), "Tipos de ataque › Órbita"
- docs/design/art.md › filas del Orbitador y el Cinturón, y la de cómo se generan (`make_orbiter.gd`)
- resources/turret_data/orbiter_fusion.tres y orbiter_level3.tres, resources/orbit_data/orbiter_level3.tres
- scripts/tools/make_orbiter.gd

## Archivos que toca
- assets/sprites/turrets/orbiter_level3/ (nueva)
- resources/sprite_frames/orbiter_level3*.tres (nuevos), resources/turret_data/orbiter_level3.tres, resources/orbit_data/orbiter_level3.tres (solo las texturas de carga e impacto)
- scripts/tools/make_orbiter.gd o un generador nuevo
- translations/textos.csv (si cambia el nombre)
- docs/design/art.md, docs/design/torretas.md

## Cómo se prueba a mano
1. Jugar un nivel con el Orbitador desbloqueado y dinero de sobra.
2. Colocarlo y mejorarlo dos veces: el nivel 3 se ve con su diseño nuevo, claramente distinto del Cinturón, en reposo, generando cargas y al chocar.
