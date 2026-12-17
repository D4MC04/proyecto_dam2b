# Brillo en los avisos de desbloqueo y botón "Volver" en vez de "Oficina"

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · GIF

## Por qué
Los avisos de "TORRETA NUEVA" y "SECTOR NUEVO" son una caja más: no transmiten que has conseguido algo que mola. Y el botón "Oficina" de los menús se quiere llamar "Volver".

## Qué hay que hacer
1. **"Oficina" → "Volver"** (ajuste, directo): los botones que hoy dicen "Oficina" son los de la victoria y la derrota (clave `BTN_MENU`). Que usen `BTN_BACK` ("Volver"), que ya existe, y quitar `BTN_MENU` si queda sin uso. "Rendirse" y "Siguiente" no cambian.
2. **Brillo en los avisos de desbloqueo** (diseño, con bocetos): un efecto de luz por fuera de la caja del aviso que remarque "oye, qué guay, has desbloqueado algo nuevo". Puede brillar, girar o ser como luz: los 3 bocetos en GIF prueban ideas distintas entre sí.
   - Sirve para los dos tipos de aviso, cada uno con su color de acento (torreta en cian, sector en ámbar).
   - Solo en las páginas de desbloqueo: la victoria con sus estrellas y la derrota siguen igual.
   - No tapa el texto, el icono ni el botón.
   - Parar hasta que el usuario apruebe un boceto; los retoques se hacen sobre el boceto, no en el juego.
3. **Otros mini arreglos:** con lo anterior terminado, el usuario pedirá más retoques pequeños en este mismo chat. Preguntárselos al acabar y no dar el ticket por cerrado hasta que los diga o diga que no hay más.

## Qué leer
- docs/design/ui.md › "VictoryScreen" (sobre todo "Desbloqueos"), "OverlayScreen" y "GameOverScreen"
- .claude/skills/design/reglas.md
- scripts/level_ui/VictoryScreen.gd › `LAST_KEY`, `set_unlocks()`, `_show_page()` y `_process()`
- scenes/level_ui/VictoryScreen.tscn › `UnlockPage` y `MenuButton`; scenes/level_ui/GameOver.tscn › el botón con `BTN_MENU`
- scripts/resources/UnlockInfo.gd › `accent`

## Archivos que toca
- scripts/level_ui/VictoryScreen.gd (y un script o shader nuevo para el efecto, si hace falta)
- scenes/level_ui/VictoryScreen.tscn y GameOver.tscn
- translations/textos.csv y los `.translation` (solo si se quita `BTN_MENU`)
- docs/design/ui.md, flujo.md y DESIGN.md (donde citan el botón "Oficina")

## Cómo se prueba a mano
1. Con una partida nueva, ganar el nivel de emergencia o un sector aún no superado: tras las estrellas salen los avisos de torreta y de sector, cada uno con su brillo por fuera de la caja.
2. En el último aviso, el botón dice "Volver" y lleva a la oficina.
3. Perder un nivel: el botón de abajo dice "Volver" y lleva a la oficina.
