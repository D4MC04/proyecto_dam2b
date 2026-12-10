# Zoom fluido a los objetos de la oficina (Sectores, panel de acceso y stats)

Estado: aceptada
Espera a: oficina-mini-arreglos
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Al pulsar la mesa del radar, el panel de acceso o el monitor de stats, la cámara se acerca y gira bien, pero al final salta a la pantalla de cerca sin fluidez, o se ve la pantalla nueva apareciendo encima de la otra (duplicada) aunque se supone que son la misma. Pasa en todas, menos en el panel de acceso y más en Sectores. Tiene que parecer que solo te acercas al objeto, no que cambias de pantalla.

## Qué hay que hacer
- Arreglar el zoom de entrada y de salida de **Sectores** (`_set_radar_zoom`), **panel de acceso** (`_set_access_zoom`) y **stats** (`_set_stats_zoom`) para que:
  - El movimiento sea fluido hasta el final, sin saltos ni cambios bruscos al llegar.
  - Nunca se vean las dos versiones a la vez: ni el fundido de `CLOSE_UP_FADE_START` (0,85) con el objeto de la oficina y el de cerca descuadrados, ni un salto de posición, tamaño o forma entre los dos.
- Dos caminos válidos, a elegir por objeto según lo que quede mejor:
  - **Continuo** (preferido para stats y panel de acceso, que ya se parecen mucho a lo de la oficina): que en `amount` 1 la oficina acercada coincida píxel a píxel con el panel de cerca (posición, escala, forma y contenido) y el cambio no se note.
  - **Como la Navedex y las opciones** (si es más sencillo, sobre todo en Sectores): se simula el acercamiento y luego hay un cambio claro de pantalla, pero el objeto de la oficina desaparece justo cuando aparece la pantalla de cerca y esta tapa el sitio donde estaba, así que no queda raro.
- Comprobar también el camino de la cámara: si la escala se interpola en lineal (`Vector2.ONE.lerp(final_scale, amount)`), el punto enfocado se desvía y frena raro al final. Puede hacer falta interpolar la escala en exponencial para que el acercamiento sea uniforme.
- No tocar el zoom de la Navedex ni el de las opciones, que ya están bien (solo si comparten código, que sigan igual).

## Qué leer
- docs/design/menu.md › "Comportamiento" (zoom a un objeto, mesa del radar, panel de acceso) y la tabla de "Oficina" (`RadarConsole`, `CombatScoreboard`, `AccessPanel`)
- .claude/skills/design/SKILL.md y su reglas.md (cambio directo, no bocetos)
- scripts/screens/MainMenu.gd › `_zoom_in()`, `_zoom_out()`, `_tween_zoom()`, `_zoom_office()`, `_set_radar_zoom()`, `_set_stats_zoom()`, `_set_access_zoom()`, `_set_tablet_zoom()` (referencia de lo que va bien), `_open_sectors()`, `_close_sectors()`
- scripts/main_menu/SectorsCloseUp.gd, StatsCloseUp.gd, AccessCloseUp.gd › `get_body_rect()`
- scripts/main_menu/RadarConsole.gd, CombatScoreboard.gd, AccessPanel.gd (cómo se pintan en la oficina)

## Archivos que toca
- scripts/screens/MainMenu.gd
- scripts/main_menu/SectorsCloseUp.gd, StatsCloseUp.gd, AccessCloseUp.gd (si hace falta que encajen)
- scripts/main_menu/RadarConsole.gd, CombatScoreboard.gd, AccessPanel.gd (si hace falta que encajen)
- docs/design/menu.md

## Cómo se prueba a mano
1. `/test` en la oficina.
2. Pulsar la mesa del radar, cerrarla con Escape y repetir con el monitor de stats y el panel de acceso de la vista izquierda.
3. En los tres, al entrar y al salir, el movimiento es fluido hasta el final, sin saltos y sin verse nunca dos pantallas a la vez. Debe parecer que te acercas al objeto.
4. La Navedex y las opciones siguen como estaban.
