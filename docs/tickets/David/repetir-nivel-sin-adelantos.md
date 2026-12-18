# Al repetir un sector, solo lo que había entonces

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
Al volver a un sector ya ganado se puede usar todo lo desbloqueado después, así que se pasa con torretas y poderes que no le tocan y pierde la gracia.

## Qué hay que hacer
- En el sector N se usan solo las torretas y los poderes que tocan en ese sector, aunque el progreso vaya más adelante: las N + 1 primeras de `GameData.turret_order` y los poderes de `POWER_UNLOCK_SECTORS` que se ganan en un sector anterior a N. La primera vez que se juega un sector no cambia nada.
- Las torretas que aún no tocan salen en la tienda bloqueadas, como ya salen las no desbloqueadas. Los poderes que no tocan, igual que hoy cuando no se tienen.
- Las mejoras de las torretas disponibles no cambian.
- El nivel de emergencia sigue con las suyas.
- La Navedex no cambia: enseña todo lo desbloqueado con el progreso (`knows_turret()`).
- El mini tutorial de los poderes no sale en un sector sin poderes.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/niveles.md › "Poderes" y "Datos de nivel" (orden de desbloqueo)
- docs/design/flujo.md › "Autoloads" (`GameState`)
- scripts/autoloads/GameState.gd › `available_turrets()`, `unlocked_powers()`, `knows_turret()`
- scripts/level/Level.gd › `setup()`
- scripts/level_ui/LevelUI.gd › `setup()`, `start_powers_tutorial()`, `_set_unlocked_powers()`
- scripts/level_ui/Sidebar.gd › donde crea los botones bloqueados
- scripts/screens/MainMenu.gd › `ExplosionCache.start_warm_up(...)` (solo comprobar que sigue valiendo)

## Archivos que toca
- scripts/autoloads/GameState.gd
- scripts/level_ui/LevelUI.gd (si hace falta)
- docs/design/niveles.md, docs/design/flujo.md

## Cómo se prueba a mano
1. Con una partida avanzada (todos los sectores abiertos), entrar en el sector 1: solo se pueden comprar el Cañón de plasma y el Lanzacohetes; las demás salen bloqueadas y no hay poderes.
2. Entrar en el sector 4: cinco torretas y solo el meteorito.
3. Entrar en el último sector: están todas las torretas y los tres poderes.
4. Abrir la Navedex: siguen todas las desbloqueadas.
