# Minigun de nivel 3: diseño propio y animación de mejora

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · GIF

## Por qué
La Minigun de nivel 3 usa los sprites de la de nivel 2, sin diseño propio ni animación de mejora: al pagarla no se nota que ha subido de nivel.

## Qué hay que hacer
Seguir las skills `design` y `mejora` (nivel 3), sin volver a preguntar cuántos bocetos ni de qué tipo: son 3, estéticos. El ataque y los números no cambian. Va en tres fases, y cada una espera el visto bueno del usuario antes de pasar a la siguiente:

1. **Bocetos del diseño.** 3 en GIF, en reposo y disparando, con los niveles 1 y 2 al lado:
   - Cada uno desarrolla la progresión que ya llevan los dos primeros niveles, o añade algo nuevo que se sienta orgánico: que parezca el paso siguiente de la misma máquina, no una pieza pegada. Lo nuevo es visual, no un ataque distinto.
   - La paleta avanza otra vez, como ya lo hace del nivel 1 (rojo) al 2 (carmesí con luz marfil).
   - Los retoques se hacen sobre el boceto, no en el juego.
2. **Animación de mejora del nivel 2 al 3.** Solo con un diseño aprobado. También se enseña primero en GIF, sin tocar el juego, con las reglas de coherencia de `mejora`: cada pieza del nivel 2 se convierte en una del 3.
3. **Al juego.** Solo con la animación aprobada: base, cañón encendido y apagado (`spin` y `off`), icono, la animación (`upgrade_frames`) y lo que cambie de fogonazo, bala e impacto, con su generador.

Los niveles 1 y 2 no cambian.

## Qué leer
- docs/design/art.md › filas de la Minigun y la Minigun pesada, "Minigun y Minigun pesada" y la entrada de `torretas/minigun_nivel2_bocetos/`
- docs/design/torretas.md › "Tubos rotativos" (incluida la luz apagada en reposo) y "Animaciones de construir, fusionar y vender"
- .claude/skills/design/reglas.md › "Placas de torretas" y las reglas de mejoras
- scripts/tools/make_minigun.py (nivel 1) y scripts/tools/make_minigun_heavy.py (nivel 2 y su animación)
- resources/turret_data/minigun_fusion.tres y minigun_level3.tres
- resources/bullet_data/minigun_level3_bullet.tres

## Archivos que toca
- scripts/tools/ (generador del nivel 3 y de su animación)
- assets/sprites/turrets/minigun_level3/ (nueva) y los bocetos descartados a assets/pending/torretas/
- resources/sprite_frames/minigun_level3*.tres (nuevos)
- resources/turret_data/minigun_level3.tres (solo aspecto: sprites, `muzzle_offset`, `upgrade_frames`). El usuario tiene números de balance sin subir en este archivo y en el de la bala: no tocarlos
- resources/bullet_data/minigun_level3_bullet.tres (solo sprites, si cambia la bala)
- docs/design/art.md y torretas.md

## Cómo se prueba a mano
1. En el nivel 3, con dinero de sobra, colocar una Minigun y mejorarla hasta el nivel 3: cada pieza del nivel 2 se convierte en una del 3, sin saltos al acabar.
2. En reposo y disparando en varias direcciones se ve como el boceto aprobado, y se reconoce como la mejora de la de nivel 2.
3. Las de nivel 1 y 2 siguen igual que antes.
