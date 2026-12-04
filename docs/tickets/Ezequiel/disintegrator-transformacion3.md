# Desintegrador: animación de mejora del Aniquilador al Reactor

Creador: Ezequiel
Responsable:
Estado: aceptada
Espera a: disintegrator-nivel3
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium

## Por qué
Al mejorar el Aniquilador al nivel 3, ahora solo sale el holograma de `play_build()`. Con esta animación se ve cómo cada pieza del Aniquilador se convierte en una del Reactor.

## Qué hay que hacer
- Va después de `disintegrator-nivel3`, porque usa sus sprites y su generador.
- Animación de unos 2,3 s, sin bucle, en `upgrade_frames` de `resources/turret_data/disintegrator_level3.tres`. Mientras dura, la torreta no dispara.
- Hoja de 64x64 por frame a 25 fps (unos 58 frames), con las animaciones `base` y `cannon` como las de la familia del Cañón. La base no gira; el cañón, con las chispas y el vapor, gira con la rotación del cañón. La genera una función nueva en `scripts/tools/make_disintegrator_level3.py`, que recorta en piezas el cañón del Aniquilador (`disintegrator_fusion/disint_cannon_idle_sheet.png`, frame 0) y usa las piezas del Reactor. Hoja en `assets/sprites/turrets/disintegrator_level3/disint_transform_sheet.png` y recurso en `resources/sprite_frames/disintegrator_level3_transform.tres`.
- Pasos:
  1. Los prismas del Aniquilador se apagan (dorado a oscuro) y se apagan las luces de las puntas de las garras.
  2. Los dos prismas se juntan en el centro y se redondean hasta ser el cristal del núcleo. "Clac" de 1 px con chispas doradas, y aparece el aro de metal del núcleo, que sale del cuerpo de debajo.
  3. Las dos garras giran hacia fuera hasta la diagonal de delante y se enderezan hasta ser los condensadores delanteros. Sus luces de la punta se convierten en las tapas.
  4. Los dos depósitos redondos de los lados bajan y giran hasta la diagonal de atrás y se alargan hasta ser los condensadores traseros.
  5. El cuerpo se estrecha y baja hasta ser la cola trasera (la ranura y los puntos pasan a ser las rejillas). De la parte de arriba del cuerpo sube la boquilla delantera.
  6. Otro "clac" con chispas y vapor en las cuatro juntas de los condensadores con el núcleo. La luz de la boquilla queda en dorado oscuro.
- El último frame es igual que el Reactor en reposo (todo apagado).
- Nada aparece de la nada ni se disuelve píxel a píxel. La base se queda en su sitio (es la misma en los dos niveles). Nada de explosiones.
- Referencia: `C:\Users\Jotaro\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_6f9fb21a-cefb-448f-845f-57a32a5f0967\disint3\sobrecarga_estados.png` (Aniquilador a la izquierda y Reactor en sus estados).

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › párrafo de `play_upgrade()` / `upgrade_frames`
- docs/design/art.md › fila "Aniquilador", entrada "Reactor" (la añade `disintegrator-nivel3`) y "Familia del cañón" (pasos de transformación de ejemplo)
- scripts/tools/make_cannon_turrets.py (transformación con capas `base` y `cannon`, como ejemplo)
- scripts/entities/Turret.gd › `play_upgrade()`

## Archivos que toca
- scripts/tools/make_disintegrator_level3.py
- assets/sprites/turrets/disintegrator_level3/disint_transform_sheet.png (nuevo)
- resources/sprite_frames/disintegrator_level3_transform.tres (nuevo)
- resources/turret_data/disintegrator_level3.tres
- docs/design/torretas.md, docs/design/art.md

## Cómo se prueba a mano
1. Jugar un nivel con el Disintegrator, colocarlo y mejorarlo a Aniquilador.
2. Mejorarlo otra vez.
3. Debería verse en unos 2,3 s cómo se apagan y se juntan los prismas en el núcleo, las garras y los depósitos giran hasta ser los cuatro condensadores en X, el cuerpo baja hasta ser la cola y sube la boquilla. Al acabar, el Reactor queda apagado y empieza a disparar.
