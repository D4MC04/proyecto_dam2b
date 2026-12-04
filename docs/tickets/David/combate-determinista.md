# El mismo setup tiene que dar siempre el mismo resultado

Estado: aceptada
Prioridad: alta
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Jugando exactamente el mismo setup, unas veces se ganan perfectas las primeras oleadas y otras no, casi al 50 %. El juego tiene que ser determinista, no de azar: si una torreta se comporta de una manera una vez, lo tiene que hacer siempre.

## Qué hay que hacer
- Encontrar y arreglar todo lo que hace que el mismo setup dé resultados distintos. Tampoco puede depender de los fps, de la velocidad (×1, ×2, ×4) ni de cuánto se espera antes de lanzar la oleada.
- Causas vistas en el código, sin medir:
  - `Turret._on_attack_timeout()`: sin enemigo a tiro, el `Timer` sigue dando vueltas. Cuando llega la primera nave, la torreta puede disparar al momento o esperar casi un cooldown entero, según cuándo se construyó y cuándo se lanzó la oleada. El Rail ya no lo hace (`_beam_ready`).
  - Las naves, las balas, el apuntado y el `Spawner` avanzan en `_process` (frames de duración variable), pero los alcances y los impactos se detectan en los pasos de física.
  - Los ataques de onda, rayo, haz y órbita salen en un frame de la animación del cañón.
- El azar que es solo visual (chispas, restos, copos) se queda.
- El movimiento no puede verse peor que ahora.
- Hacer una prueba automática que repita el mismo setup muchas veces, con distintos fps, velocidades y esperas, y compare bajas, vida de la estación y dinero. Tienen que salir idénticos. Pasarla antes del arreglo, para ver el fallo, y después.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › "Objetivo", "Apuntado", "Disparo" y "Sobrecalentamiento"
- docs/design/niveles.md › "Spawner"
- scripts/entities/Turret.gd › `_process()`, `_physics_process()`, `_on_attack_timeout()`, `_on_cannon_frame_changed()` y `_get_target()`
- scripts/entities/Bullet.gd, y `_process()` de Enemy.gd, Orbit.gd, FocusBeam.gd y Beam.gd
- scripts/level/Spawner.gd › `_process()`
- scripts/tools/UpgradeDelayTest.gd (ejemplo de escena que mide)

## Archivos que toca
- scripts/entities/ › Turret, Bullet, Enemy, Orbit, FocusBeam, Beam, Chain y Pulse
- scripts/level/Spawner.gd
- scripts/tools/ (la prueba)
- project.godot (solo si hace falta para la física)
- docs/design/torretas.md y docs/design/niveles.md

## Cómo se prueba a mano
1. Jugar varias veces las primeras oleadas del nivel 1 con las mismas torretas en las mismas casillas.
2. El resultado debería ser siempre el mismo, también en ×4 y esperando más o menos antes de lanzar cada oleada.
