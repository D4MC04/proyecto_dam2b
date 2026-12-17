# Animación de sobrecalentamiento de la Ametralladora

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · GIF

## Por qué
Cuando la Ametralladora se sobrecalienta se ve fea: la torreta entera parpadea en rojo, con dos círculos naranjas planos en la punta y chispas de 1 px hacia todos lados. No pega con el diseño nuevo de los tres niveles.

## Qué hay que hacer
- Seguir la skill `design`: 3 bocetos en GIF, distintos entre sí, sobre la torreta real. Cada uno enseña el ciclo entero: dispara y se calienta, se sobrecalienta, está parada y vuelve a disparar. Enseñarlo en los tres niveles, que tienen paletas distintas, al menos en el boceto elegido.
- Tiene que quedar claro de un vistazo que la torreta está parada por calor, y no por un EMP ni por no tener enemigos.
- La animación dura lo que dura la Parada de cada nivel (2,5, 2 y 1,5 s hoy), leída de sus datos, no fija: el usuario la cambia en el panel de balanceo.
- Parar hasta que el usuario apruebe un boceto; los retoques se hacen sobre el boceto, no en el juego.
- Solo cambia el aspecto: ni los números, ni cuándo se para, ni cuándo vuelve a disparar. El combate sigue siendo determinista, y con un EMP el efecto se congela como ahora.

## Qué leer
- docs/design/torretas.md › "Sobrecalentamiento", "Tubos rotativos" (incluida la luz apagada en reposo) y "Apagada por EMP"
- docs/design/art.md › "Minigun y Minigun pesada" y "Minigun pesada III"
- .claude/skills/design/reglas.md
- scripts/entities/HeatGlow.gd (halo y chispas)
- scripts/entities/Turret.gd › `HEAT_TINT`, `OVERHEAT_FLASH`, `OVERHEAT_BLINK`, `_update_overheat()`, `_show_heat()` y `_set_heat_tint()`

## Archivos que toca
- scripts/entities/HeatGlow.gd
- scripts/entities/Turret.gd (solo el aspecto del calor)
- assets/sprites/turrets/minigun*/ y scripts/tools/make_minigun*.py (solo si el boceto elegido necesita sprites)
- docs/design/torretas.md y art.md

## Cómo se prueba a mano
1. En el nivel 3, con dinero de sobra, poner una Ametralladora de cada nivel junto al camino y lanzar una oleada.
2. Dejarlas disparar hasta que se sobrecalienten: se ve la animación aprobada, dura lo que la Parada de cada una y vuelven a disparar sin saltos.
3. Mirarlas apuntando en varias direcciones: el efecto gira con el cañón y no se descoloca.
