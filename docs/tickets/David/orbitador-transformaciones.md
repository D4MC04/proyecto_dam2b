# Orbitador: animaciones de mejora a nivel 2 y a nivel 3

Estado: aceptada
Espera a: orbitador-nivel3
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium

## Por qué
Al mejorar el Orbitador a Cinturón y el Cinturón al nivel 3 solo sale el holograma de construir. Les falta su animación de transformación, como al Lanzamisiles o la Lámpara de plasma.

## Qué hay que hacer
- Dos animaciones (`upgrade_frames`): Orbitador → Cinturón (en `orbiter_fusion.tres`) y Cinturón → nivel 3 (en `orbiter_level3.tres`, con el diseño de `orbitador-nivel3`).
- Seguir las reglas de la animación de transformación de `.claude/skills/mejora/SKILL.md`: cada pieza del nivel anterior se mueve y se convierte en una del siguiente, la base se queda en su sitio, golpes de 1 px, chispas y vapor; unos 2-2,5 s; nada aparece de la nada. El último frame igual que la torreta nueva en reposo.
- Generarlas con código como las demás (ver los generadores de `scripts/tools/*transform*`), a partir de las piezas reales de cada nivel.
- El Orbitador no gira el cañón. Usar el formato de `upgrade_frames` que haya en main al empezar (si ya entró `mejora-sin-girar-canon`, el de dos capas, con la del cañón sin girar).
- Si hace falta, enseñar un GIF de cada una antes de meterla en el juego (skill `design`).

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › "Animaciones de construir, fusionar y vender"
- docs/design/art.md › filas del Orbitador, el Cinturón y el nivel 3
- scripts/entities/Turret.gd › `play_upgrade()`
- Un generador de transformación existente como ejemplo (`scripts/tools/make_tesla_lamp_transform.gd`) y `scripts/tools/make_orbiter.gd`

## Archivos que toca
- scripts/tools/ (generador nuevo de las dos animaciones)
- assets/sprites/turrets/orbiter_fusion/ y orbiter_level3/ (hojas de la transformación)
- resources/sprite_frames/orbiter_fusion_transform.tres y orbiter_level3_transform.tres (nuevos)
- resources/turret_data/orbiter_fusion.tres, resources/turret_data/orbiter_level3.tres
- docs/design/torretas.md, docs/design/art.md

## Cómo se prueba a mano
1. Jugar un nivel con el Orbitador desbloqueado y dinero de sobra.
2. Mejorar un Orbitador a Cinturón: se ve la transformación pieza a pieza y acaba igual que el Cinturón en reposo.
3. Mejorarlo al nivel 3: lo mismo, del Cinturón al nivel 3.
