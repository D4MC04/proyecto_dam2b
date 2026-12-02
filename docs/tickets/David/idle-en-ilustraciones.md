# Animaciones de reposo en todos los sitios que muestran torretas o naves

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium

## Por qué
En algunos sitios las torretas y las naves salen quietas (un frame suelto) en vez de con su animación de reposo (las torretas con su cañón en bucle y las naves con la llama del motor). Ahora mismo pasa en el escáner de la ficha del panel izquierdo, y ya ha pasado antes en otros sitios: el usuario no quiere tener que ir encontrándolos uno a uno.

## Qué hay que hacer
- **Escáner de la ficha** (`InfoPanel`): al inspeccionar, `IconRect` es un `TextureRect` con `get_inspect_icon()` (en torretas el icono; en enemigos el primer frame de `up`). Cambiarlo para que se vea animado: torreta con base y cañón en reposo en bucle (como `TurretButton._play_idle()`, `default` o `spin`), nave con su animación `up` (motor) en bucle, a la misma escala y en el mismo sitio que ahora. Ampliar el contrato `InspectableData` con lo que haga falta para eso (por ejemplo los `SpriteFrames` y la animación de reposo) en vez de distinguir torretas de enemigos en la ficha.
- **Revisar todos los demás sitios** donde se dibuja una torreta o una nave (Grep de `sprite_frames`, `get_frame_texture`, `get_inspect_icon`, `.icon`, `draw_texture` en `scripts/` y de `AnimatedSprite2D`/`TextureRect` en `scenes/`) y poner la animación de reposo donde falte. Candidatos vistos: `ArchiveTablet` (hologramas con el frame 0 de `up`), la vista previa al colocar de `BuildManager` (`_sprite.texture = data.icon`), `NavedexShowcase`, `UnlockInfo`/desbloqueos y el resumen de partida. Los que ya la tienen (`TurretButton`, `VictoryScreen`, `StatsPainter`) se dejan. Si en algún sitio un frame quieto es a propósito (por ejemplo un icono de 8x8), dejarlo y decirlo en el resumen final.
- Sacar la lógica común de "qué animación es el reposo y ponerla en bucle" a una función estática compartida si se repite (hoy está en `TurretButton._play_idle()` y `VictoryScreen._idle_animation()`), y usarla en todos los sitios.
- **Apuntar la regla** para que no se olvide: en `.claude/skills/design/reglas.md` y en `docs/design/art.md` › "Animaciones": siempre que se muestre una torreta o una nave en cualquier sitio (UI, menús, fichas, hologramas, previsualizaciones), va con su animación de reposo (torreta: base y cañón en bucle; nave: motor), nunca un frame suelto.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/ui.md › la ficha (`IdleView`, `show_inspected`, `InspectableData`, `ScannerDisplay`) y el botón de torreta (`IconRect`)
- docs/design/art.md › "Animaciones"
- .claude/skills/design/reglas.md
- scripts/level_ui/InfoPanel.gd › `show_inspected()`, `_show_detail()`; scenes/level_ui/InfoPanel.tscn › `IconPad`, `IconRect`
- scripts/resources/InspectableData.gd, scripts/resources/TurretData.gd y EnemyData.gd › `get_inspect_icon()`
- scripts/level_ui/TurretButton.gd › `_play_idle()`; scripts/level_ui/VictoryScreen.gd › `_idle_animation()`

## Archivos que toca
- scripts/level_ui/InfoPanel.gd, scenes/level_ui/InfoPanel.tscn
- scripts/resources/InspectableData.gd, TurretData.gd, EnemyData.gd
- Los sitios que falten de la revisión (posibles: scripts/main_menu/ArchiveTablet.gd, scripts/level/BuildManager.gd › `_update_preview()`, scripts/screens/NavedexShowcase.gd)
- .claude/skills/design/reglas.md, docs/design/art.md, docs/design/ui.md

## Cómo se prueba a mano
1. Jugar el nivel 1 y hacer clic derecho en una torreta de la barra y luego en una nave: en el escáner de la ficha la torreta mueve su cañón en reposo y la nave enseña la llama del motor.
2. Pasar por los demás sitios que se hayan cambiado (los dice el resumen del ticket) y ver que se mueven igual.
