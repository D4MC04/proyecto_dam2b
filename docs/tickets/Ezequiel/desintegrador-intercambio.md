# Disintegrator: el nivel 1 estrena el aspecto del Reactor y el nivel 3 hereda el magenta

Creador: Ezequiel
Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
El diseño del Reactor (reactor en X, dorado) gustó más como torreta de nivel 1, y el Disintegrator magenta de ahora pasa a ser el nivel 3. Pedido por el usuario aunque la skill `mejora` dice que el nivel 1 no cambia.

## Qué hay que hacer
Solo se cambia el aspecto. Los números de cada nivel (coste, daño por segundo, `level_time`, alcance, `muzzle_offset`) siguen igual en los tres `turret_data` y en los tres `focus_beam_data`.
- **Nivel 1 (Disintegrator, 450 €):** el aspecto del Reactor tal cual, con su dorado: su cañón (`disintegrator_level3.tres` y `disintegrator_level3_cannon.tres`), su icono y la placa, el haz, la boca, el impacto y la muerte dorados que hoy usa el Reactor (los del Aniquilador).
- **Nivel 3 (1800 €):** el aspecto del Disintegrator magenta de ahora tal cual, sin retocarlo ni recolorearlo: su placa, su cañón, su icono, su haz, su boca, su impacto y su muerte (`assets/sprites/turrets/disintegrator/` y sus `sprite_frames`).
- Cambiar solo a qué `SpriteFrames`, texturas e icono apunta cada `turret_data` y cada `focus_beam_data`. No mover ni renombrar sprites ni carpetas, y no cambiar ningún `uid=` ni ningún `id` de `ext_resource` existente.
- Quitar `upgrade_frames` de `resources/turret_data/disintegrator_level3.tres`: la transformación Aniquilador → Reactor ya no cuadra. Al mejorar al nivel 3 sale el holograma genérico hasta que haya un ticket con su animación propia. No borrar `disintegrator_level3_transform.tres` ni `disint_transform_sheet.png`.
- El nivel 2 (Aniquilador) no se toca: el usuario dirá qué hacer con él.
- Actualizar `docs/design/art.md` (tabla de paletas, entradas "Aniquilador" y "Reactor": qué nivel lleva cada aspecto y que la transformación ya no se usa) y la línea del Disintegrator en `docs/design/torretas.md` (quitar el Reactor de la lista de torretas con `upgrade_frames`).

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/art.md › "Paleta" (filas Disintegrator, Aniquilador y Reactor) y la entrada "Reactor"
- docs/design/torretas.md › la tabla de niveles del Disintegrator y el párrafo de `upgrade_frames` ("Al mejorar, `BuildManager.upgrade_selected()`…")
- resources/turret_data/disintegrator.tres y disintegrator_level3.tres (`icon`, `sprite_frames`, el cañón, `focus_beam`, `upgrade_frames`)
- resources/focus_beam_data/disintegrator.tres y disintegrator_level3.tres (texturas del haz, boca, impacto y muerte)

## Referencias
Resumen del pedido en la carpeta de notas del chat central: `C:\Users\Jotaro\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_6f9fb21a-cefb-448f-845f-57a32a5f0967\desintegrador-intercambio.md`.

## Archivos que toca
- resources/turret_data/disintegrator.tres
- resources/turret_data/disintegrator_level3.tres
- resources/focus_beam_data/disintegrator.tres
- resources/focus_beam_data/disintegrator_level3.tres
- docs/design/art.md
- docs/design/torretas.md

## Cómo se prueba a mano
1. Jugar un nivel con el Disintegrator desbloqueado (nivel 9) y colocar uno.
2. Debería verse el reactor en X dorado, y su haz, su boca y su impacto dorados. Al disparar se encienden los tubos según el nivel del haz.
3. Mejorarlo dos veces: el nivel 2 sigue siendo el Aniquilador y, al pasar al 3, sale el holograma y queda el Disintegrator magenta de antes, con su haz magenta.
4. Comprobar en la ficha que el daño, el alcance y el precio de cada nivel son los de antes.
