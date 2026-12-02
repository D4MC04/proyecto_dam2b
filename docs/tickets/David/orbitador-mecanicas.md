# Orbitador: mecánicas nuevas del nivel 2 y del nivel 3

Estado: aceptada
Espera a: orbitador-transformaciones
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
El Cinturón y el nivel 3 solo suben números respecto al Orbitador (más cargas, más daño, más área, más velocidad). El usuario quiere que cada nivel tenga su propia mecánica.

## Qué hay que hacer
- **Antes de nada, preguntar al usuario** si ya tiene en mente las mecánicas del nivel 2 y del 3 o si quiere propuestas. Si quiere propuestas, dar 3 por nivel en texto, con números, siguiendo `.claude/skills/mejora/SKILL.md`: se mantiene el ataque de órbita y se le añade una mecánica que se vea y se sienta; la del nivel 3 es distinta de la del 2 y la conserva. El usuario elige.
- Implementar las elegidas en `Orbit.gd`/`OrbitData` (y en `TurretData` si hace falta) con sus números en `resources/orbit_data/orbiter_fusion.tres` y `orbiter_level3.tres`. Coste del nivel 3: 2 × el del nivel 2; daño, alcance, cadencia y la mecánica tienen que justificarlo.
- La mecánica se tiene que ver: si necesita cambios en las cargas, el impacto o el emisor, hacerlos sin romper el diseño ni las animaciones de transformación de los tickets anteriores.
- Revisar el efecto del Amplificador sobre el Orbitador (`ORBIT_SPEED`) con las mecánicas nuevas.
- El nivel 1 no cambia.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › "Mejorar (fusión)", "Nivel 3 (provisional)", el balance de DPS (filas del Orbitador y el Cinturón), "Amplificador" (fila del Orbitador) y "Tipos de ataque › Órbita"
- scripts/entities/Orbit.gd, scripts/resources/OrbitData.gd
- resources/orbit_data/orbiter.tres, orbiter_fusion.tres y orbiter_level3.tres

## Archivos que toca
- scripts/entities/Orbit.gd, scripts/resources/OrbitData.gd
- resources/orbit_data/orbiter_fusion.tres, resources/orbit_data/orbiter_level3.tres, resources/turret_data/orbiter_fusion.tres, resources/turret_data/orbiter_level3.tres
- translations/textos.csv (descripciones)
- assets/sprites/turrets/orbiter_fusion/ y orbiter_level3/ (solo si la mecánica necesita algo visible nuevo)
- docs/design/torretas.md

## Cómo se prueba a mano
1. Jugar un nivel con el Orbitador desbloqueado y dinero de sobra.
2. Mejorarlo a Cinturón y ver su mecánica nueva en acción contra una oleada.
3. Mejorarlo al nivel 3 y ver que conserva la del nivel 2 y añade la suya.
