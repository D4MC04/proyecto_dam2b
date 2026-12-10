# Rediseño visual de la Minigun (3 niveles)

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · GIF (con los tubos girando)

## Por qué
La Minigun de nivel 1 (la "casera") es muy fea, y la familia entera tiene un concepto básico. El Cañón doble y el Lanzacohetes partían de algo parecido y ahora están mucho más refinados y chulos: la Minigun necesita ese mismo salto.

## Qué hay que hacer
Por pasos, **esperando el visto bueno del usuario entre cada uno** (no avanzar al siguiente sin él):
1. **Bocetos del diseño base (3):** partir del sprite actual de la Minigun pesada (nivel 2, que también usa el nivel 3) como base del nuevo nivel 1 y hacerlo más interesante, con el nivel de refinamiento del Cañón doble/Lanza dorada y del Lanzacohetes. Enseñar los 3 y esperar a que el usuario elija.
2. **Niveles 2 y 3:** con el elegido, diseñar los otros dos niveles para que se note la mejora a simple vista. Enseñar y esperar el visto bueno.
3. **Animaciones:** giro de los tubos (`spin`), fogonazo, bala e impacto si cambian, y animación de mejora (transformación 1 → 2 y 2 → 3), como en el Lanzacohetes y el Orbitador. Enseñar en GIF y esperar el visto bueno.
4. **Implementar en el juego:** generador (`scripts/tools/make_minigun.gd` o el que lo sustituya), sprites de los tres niveles (el nivel 3 con los suyos propios), `SpriteFrames` y el icono. Antes de este paso, traer `main` al worktree: `minigun-calentamiento` toca los mismos `turret_data/minigun*.tres`.
- Sin tocar stats. Paleta naranja trazadora de la Minigun (y el rojo de la pesada, si se mantiene) en docs/design/art.md.
- Los bocetos descartados y los sprites sustituidos van a `assets/pending/torretas/`.

## Qué leer
- .claude/skills/design/SKILL.md y su reglas.md
- .claude/skills/mejora/SKILL.md (reglas de mejora y transformación de torretas)
- docs/design/art.md › entradas "Minigun y Minigun pesada", "Lanzacohetes, Lanzamisiles y Lanzamisiles II" y la del Cañón doble/Lanza dorada; tabla de paletas (Minigun, Minigun pesada)
- docs/design/torretas.md › "Tubos rotativos" (cómo se usa `spin`)
- scripts/tools/make_minigun.gd
- assets/sprites/turrets/minigun_fusion/ (base del nuevo diseño) y assets/sprites/turrets/turret_fusion/, turret_level3/, turret2*/ (referencia de nivel de detalle)

## Archivos que toca
- scripts/tools/make_minigun.gd
- assets/sprites/turrets/minigun/, minigun_fusion/ (y minigun_level3/ nueva)
- resources/sprite_frames/minigun*.tres
- resources/turret_data/minigun_level3.tres (sus sprites propios)
- assets/pending/torretas/
- docs/design/art.md

## Cómo se prueba a mano
1. En cada paso, elegir o aprobar los bocetos/GIF que enseña el chat.
2. Tras implementar, `/test` en un nivel con Minigun: colocar una, mejorarla dos veces y verla disparar en los tres niveles.
3. Deberían verse los tres diseños nuevos, los tubos girando según la cadencia y la animación de mejora entre niveles.
