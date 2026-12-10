# Transiciones entre la oficina y los niveles

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · GIF

## Por qué
Ir de la oficina a un nivel, o volver de un nivel a la oficina (rindiéndose, ganando o perdiendo), es un corte seco y queda muy anticlimático. Ir a un nivel ya hace el salto al hiperespacio, pero se lanza con la pantalla de Sectores abierta y no se ve el ventanal, así que el salto casi ni se ve.

## Qué hay que hacer
Proponer en bocetos cómo animar los dos sentidos, enseñarlos y esperar a que el usuario elija antes de implementar:
- **Ir a un nivel** (DESPLEGAR / REPETIR o doble clic en el radar): que se vea el salto al hiperespacio. Idea del usuario, a valorar: que la pantalla de Sectores se cierre sola (el zoom inverso de la mesa) y después se haga el salto con el ventanal a la vista. Otras ideas valen si quedan mejor.
- **Volver a la oficina** desde un nivel: al rendirse (y "Saltar" en el nivel de emergencia), al ganar ("Oficina" de la victoria) y al perder ("Oficina" de la derrota). Idea del usuario, a valorar: reusar el tapado y destapado (`ScreenWipe`) que se usa al pasar de la pantalla de inicio a la oficina.
- Con lo elegido, implementarlo: que no tape más tiempo del necesario y que respete lo que ya hace cada salida (el nivel de emergencia se da por hecho, el tutorial de la oficina sigue después, etc.).
- No tocar el reinicio del nivel (ya tiene su fundido a blanco) ni "Siguiente sector".

## Qué leer
- .claude/skills/design/SKILL.md y su reglas.md
- docs/design/menu.md › "Salto al hiperespacio", "Mesa del radar" (en "Comportamiento"), "Pantalla de inicio" (Entrar) y "ScreenWipe"
- docs/design/ui.md › pantallas de derrota y victoria, y "Saltar" del nivel de emergencia
- scripts/screens/MainMenu.gd › `_open_level()`, `_hyperspace_jump()`, `_open_sectors()`, `_close_sectors()`, `_set_radar_zoom()`
- scripts/screens/Game.gd › `_on_action_requested()`, `_quit_to_menu()`, `_restart_level()` (su fundido, de referencia), `from_hyperspace`
- scripts/screens/StartScreen.gd › `_enter_slot()` (uso de `ScreenWipe`)

## Archivos que toca
- scripts/screens/MainMenu.gd
- scripts/screens/Game.gd
- el script de `ScreenWipe` (si hace falta)
- docs/design/menu.md, docs/design/ui.md

## Cómo se prueba a mano
1. `/test` en la oficina (`--office`).
2. Abrir Sectores y DESPLEGAR un sector: se ve la transición elegida y el salto al hiperespacio, y entra el nivel.
3. En el nivel: rendirse desde la pausa, ganar y volver con "Oficina", y perder y volver con "Oficina". En las tres se ve la transición de vuelta en vez del corte seco.
4. En el nivel de emergencia, "Saltar" también la hace y después sigue el tutorial de la oficina.
