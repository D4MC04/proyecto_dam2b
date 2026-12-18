# Cambiar qué logros hay, sus niveles y sus cantidades

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
David quiere rehacer la lista de logros: cuáles hay, cuántos niveles tiene cada uno y qué cantidad pide cada nivel. Aquí solo la parte funcional; los iconos van después, en `logros-iconos`.

## Qué hay que hacer
- **Hablarlo primero:** al empezar, enseñar en una tabla los logros de hoy (qué cuenta cada uno, niveles y cantidades) y esperar a que David dicte los cambios. No proponer lista ni opciones, ni tocar nada hasta entonces.
- Aplicar en `GameState` la lista que diga, con sus contadores nuevos si hacen falta. Nombres y descripciones, en `translations/textos.csv` (solo en español; el inglés se hace antes del release).
- Hoy un logro tiene 3 niveles o 1. Si pide otro número, adaptar las fases (`PHASE_*`, colores y nombres) preguntando solo lo que falte.
- Las partidas guardadas siguen cargando: se conserva lo conseguido en los logros que se quedan, se recalcula con los contadores y se ignoran los que ya no existen. Lo mismo al importar una partida (`SaveTransfer`).
- Los logros nuevos llevan un icono y una medalla provisionales, para que nada falle hasta `logros-iconos`.
- La vitrina tiene 11 sitios (`OfficeLayout.RIGHT.medals`): que no falle si hay más o menos logros. Recolocarlas bien es de `logros-iconos`.
- Dejar en `docs/design/menu.md` › "Logros" la tabla nueva: es la que usará `logros-iconos`.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/menu.md › "Logros"
- scripts/autoloads/GameState.gd › `ACHIEVEMENTS`, `SECRET_ACHIEVEMENTS`, `LEGACY_ACHIEVEMENTS`, `PHASE_*`, `get_goals()`, `get_progress()`, `register_win()`, `register_fusion()`, `_update_phases()`, `_read_phases()`
- scripts/SaveTransfer.gd › la comprobación de los logros
- scripts/main_menu/MedalCase.gd › `_ready()`, `_draw_object()`
- scripts/level_ui/AchievementToast.gd › `ICON_PATH`
- scripts/screens/DevLaunch.gd › lo de `--medals`

## Archivos que toca
- scripts/autoloads/GameState.gd
- scripts/SaveTransfer.gd
- scripts/main_menu/MedalCase.gd
- scripts/screens/DevLaunch.gd
- scripts/level/ (solo si hay contadores nuevos)
- translations/textos.csv
- assets/ui/achievements/ y assets/sprites/office/medal_*.png (provisionales de los nuevos)
- docs/design/menu.md

## Cómo se prueba a mano
1. Cargar una partida que ya tenga logros: los que siguen existiendo conservan lo conseguido.
2. En la oficina, mirar la vitrina: cada medalla enseña su nombre y la meta nueva.
3. Jugar hasta conseguir uno de los cambiados: sale el aviso al llegar a la cantidad acordada.
