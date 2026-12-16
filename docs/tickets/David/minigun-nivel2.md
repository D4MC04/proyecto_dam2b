# Minigun de nivel 2: diseño nuevo a partir de la media luna

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · GIF

## Por qué
La Minigun de nivel 1 ya tiene su diseño nuevo (media luna) y la de nivel 2 sigue con el antiguo: no parecen la misma familia.

## Qué hay que hacer
- Seguir las skills `design` y `mejora` (nivel 2), sin volver a preguntar cuántos bocetos ni de qué tipo: son 3, estéticos. El ataque y los números no cambian.
- Enseñar 3 bocetos en GIF, disparando y en reposo, al lado del nivel 1:
  - Dos usan los conductos de luz de `assets/pending/torretas/minigun_nivel2_conductos/`: las piezas de los lados comparten la luz de la media luna y las balas corren también por ellas. Tienen que ser distintos entre sí y no recordar al Rail Gauss (por eso los conductos no fueron al nivel 1).
  - El tercero es una propuesta diferente, sin los conductos.
- Parar hasta que el usuario apruebe uno; los retoques se hacen sobre el boceto, no en el juego.
- Con el diseño aprobado, ponerlo en el juego: base, cañón, icono y lo que cambie de fogonazo, bala e impacto, con su generador.
- Solo entonces, la animación de mejora del nivel 1 al 2 (`upgrade_frames`), con las reglas de coherencia de `mejora`. No proponerla ni enseñarla antes de que el diseño esté aprobado.
- El nivel 3 usa hoy los sprites del nivel 2, así que cambiará con él: decírselo al usuario al enseñar los bocetos. Su diseño propio no entra en este ticket.

## Qué leer
- docs/design/art.md › filas de la Minigun y la Minigun pesada, "Minigun y Minigun pesada" y las entradas de `assets/pending/torretas/minigun_*`
- docs/design/torretas.md › "Tubos rotativos" (incluida la luz apagada en reposo) y "Animaciones de construir, fusionar y vender"
- .claude/skills/design/reglas.md › "Placas de torretas"
- scripts/tools/make_minigun.py (nivel 1) y `make_minigun_conductos.py` de la carpeta de referencia
- resources/turret_data/minigun_fusion.tres y minigun_level3.tres

## Archivos que toca
- scripts/tools/ (generador del nivel 2 y de la animación)
- assets/sprites/turrets/minigun_fusion/ y los sprites de antes a assets/pending/
- resources/sprite_frames/minigun_fusion*.tres
- resources/turret_data/minigun_fusion.tres y minigun_level3.tres (solo aspecto: `muzzle_offset`, `cannon_shader`, `upgrade_frames`)
- docs/design/art.md y torretas.md

## Cómo se prueba a mano
1. Colocar una Minigun en el nivel 3 y mejorarla: cada pieza del nivel 1 se convierte en una del nivel 2, sin saltos al acabar.
2. En reposo y disparando en varias direcciones se ve como el boceto aprobado, y se reconoce como la mejora de la de nivel 1.
3. Mejorarla al nivel 3: se ve y dispara bien.
